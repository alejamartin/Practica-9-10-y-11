-- ============================================================================
-- MIGRACION 008: TABLA HISTORICA DE ORDENES DE REPOSICION (ejercicio 2.4)
-- Aqui van las ordenes cerradas (Recibida o Cancelada) con mas de 30 dias.
-- Sin llaves foraneas hacia almacena: el historial no debe bloquear cambios al inventario.
-- ============================================================================

DROP TABLE IF EXISTS orden_reposicion_historial;

CREATE TABLE orden_reposicion_historial (
    id_orden             INT          NOT NULL,
    id_sucursal          INT          NOT NULL,
    id_medicamento       INT          NOT NULL,
    id_proveedor         INT          NOT NULL,
    fecha                DATE         NOT NULL,
    cantidad_solicitada  INT          NOT NULL,
    estado               VARCHAR(20)  NOT NULL,
    fecha_archivo        DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_orden_historial PRIMARY KEY (id_orden),
    CONSTRAINT ck_orden_historial_cantidad CHECK (cantidad_solicitada > 0),
    CONSTRAINT ck_orden_historial_estado CHECK (estado IN ('Recibida', 'Cancelada'))
);
