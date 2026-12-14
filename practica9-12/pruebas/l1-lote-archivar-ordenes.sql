-- Prueba 2.4: edicion en lote dentro de UNA transaccion.
-- Situacion: archivar las ordenes de reposicion cerradas hace mas de 30 dias y cancelar
-- (antes de archivarlas) las pendientes abandonadas hace mas de 90 dias.
-- Combina UPDATE, INSERT ... SELECT y DELETE con subconsulta. Usa una fecha de corte fija
-- (2026-12-01) para que el resultado no cambie con el dia en que se ejecute.
-- Termina con ROLLBACK para no alterar la base; cambie ROLLBACK por COMMIT para aplicarlo de verdad.
\echo '--- 2.4: archivar ordenes de reposicion (una sola transaccion) ---'
BEGIN;

-- Preparacion: cinco ordenes de prueba con distinta antiguedad y estado.
INSERT INTO orden_reposicion (id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado) VALUES
  (801, 1, 101, 1, DATE '2026-08-01', 10, 'Recibida'),   -- cerrada y vieja      -> se archiva
  (802, 1, 103, 2, DATE '2026-10-15', 15, 'Cancelada'),  -- cerrada y vieja      -> se archiva
  (803, 2, 104, 3, DATE '2026-11-25', 20, 'Recibida'),   -- cerrada pero reciente -> se queda
  (804, 3, 105, 1, DATE '2026-05-01', 25, 'Pendiente'),  -- pendiente abandonada -> se cancela y se archiva
  (805, 1, 102, 3, DATE '2026-11-20',  5, 'Pendiente');  -- pendiente reciente   -> se queda

CREATE TEMP TABLE conteo AS
SELECT 'antes'::text AS momento,
       (SELECT COUNT(*) FROM orden_reposicion)           AS vivas,
       (SELECT COUNT(*) FROM orden_reposicion_historial) AS historial;

\echo 'Paso 1 (UPDATE): cancelar pendientes con mas de 90 dias'
WITH cambiadas AS (
    UPDATE orden_reposicion
    SET estado = 'Cancelada'
    WHERE estado = 'Pendiente'
      AND fecha < DATE '2026-12-01' - 90
    RETURNING id_orden, estado
)
SELECT * FROM cambiadas ORDER BY id_orden;

\echo 'Paso 2 (INSERT ... SELECT): copiar al historial las cerradas con mas de 30 dias'
WITH copiadas AS (
    INSERT INTO orden_reposicion_historial
           (id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado, fecha_archivo)
    SELECT id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado, DATE '2026-12-01'
    FROM orden_reposicion
    WHERE estado IN ('Recibida', 'Cancelada')
      AND fecha < DATE '2026-12-01' - 30
    RETURNING id_orden, estado
)
SELECT * FROM copiadas ORDER BY id_orden;

\echo 'Paso 3 (DELETE con subconsulta): borrar de orden_reposicion lo que ya esta en el historial'
WITH borradas AS (
    DELETE FROM orden_reposicion
    WHERE id_orden IN (SELECT id_orden FROM orden_reposicion_historial)
    RETURNING id_orden
)
SELECT * FROM borradas ORDER BY id_orden;

INSERT INTO conteo
SELECT 'despues',
       (SELECT COUNT(*) FROM orden_reposicion),
       (SELECT COUNT(*) FROM orden_reposicion_historial);

\echo 'Conteos antes y despues (vivas + historial debe seguir igual):'
SELECT momento, vivas, historial, vivas + historial AS total
FROM conteo
ORDER BY momento;

DO $$
DECLARE
    v_total_antes    INT;
    v_total_despues  INT;
    v_duplicadas     INT;
    v_historial      INT[];
    v_vivas_prueba   INT[];
BEGIN
    SELECT vivas + historial INTO v_total_antes   FROM conteo WHERE momento = 'antes';
    SELECT vivas + historial INTO v_total_despues FROM conteo WHERE momento = 'despues';
    IF v_total_antes <> v_total_despues THEN
        RAISE EXCEPTION 'FALLO 2.4: se perdieron o duplicaron renglones (% antes, % despues)', v_total_antes, v_total_despues;
    END IF;

    SELECT COUNT(*) INTO v_duplicadas
    FROM orden_reposicion o
    JOIN orden_reposicion_historial h ON h.id_orden = o.id_orden;
    IF v_duplicadas <> 0 THEN
        RAISE EXCEPTION 'FALLO 2.4: % orden(es) quedaron en las dos tablas', v_duplicadas;
    END IF;

    SELECT ARRAY_AGG(id_orden ORDER BY id_orden) INTO v_historial FROM orden_reposicion_historial;
    SELECT ARRAY_AGG(id_orden ORDER BY id_orden) INTO v_vivas_prueba
    FROM orden_reposicion WHERE id_orden BETWEEN 801 AND 805;
    IF v_historial IS DISTINCT FROM ARRAY[801, 802, 804] OR v_vivas_prueba IS DISTINCT FROM ARRAY[803, 805] THEN
        RAISE EXCEPTION 'FALLO 2.4: reparto inesperado (historial=%, vivas de prueba=%)', v_historial, v_vivas_prueba;
    END IF;
    IF (SELECT estado FROM orden_reposicion_historial WHERE id_orden = 804) <> 'Cancelada' THEN
        RAISE EXCEPTION 'FALLO 2.4: la orden 804 debio archivarse como Cancelada';
    END IF;

    RAISE NOTICE 'OK 2.4: total % = %; historial = %; vivas de prueba = %; ninguna duplicada',
                 v_total_antes, v_total_despues, v_historial, v_vivas_prueba;
END $$;

ROLLBACK;

-- Despues del ROLLBACK la base quedo como estaba.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM orden_reposicion WHERE id_orden BETWEEN 801 AND 805)
       OR EXISTS (SELECT 1 FROM orden_reposicion_historial) THEN
        RAISE EXCEPTION 'FALLO 2.4: el ROLLBACK no dejo la base como estaba';
    END IF;
    RAISE NOTICE 'OK 2.4: tras el ROLLBACK no quedan ordenes de prueba ni historial';
END $$;
