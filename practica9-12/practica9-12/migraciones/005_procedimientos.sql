-- ============================================================================
-- MIGRACION 005: PROCEDIMIENTOS ALMACENADOS - FARMACIA VITALMED (ejercicio 4.3)
-- Requiere: 001 (esquema), 001_z (datos) y 004 (disparadores).
-- Un CALL se ejecuta dentro de una sola transaccion: si alguna instruccion
-- falla o se lanza RAISE EXCEPTION, PostgreSQL deshace TODO lo que el
-- procedimiento haya escrito hasta ese momento. Por eso no se usa COMMIT ni
-- ROLLBACK dentro de los procedimientos.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- PROCEDIMIENTO 1: registrar una venta de un medicamento en una sucursal.
-- Toca: venta, detalle_venta, receta (si el medicamento es de receta) y, por
-- medio del disparador trg_detalle_stock, almacena.
-- Devuelve el id de la venta creada en p_id_venta (parametro INOUT).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_registrar_venta(
    p_id_empleado     INT,
    p_id_medicamento  INT,
    p_cantidad        INT,
    p_folio           VARCHAR,
    p_id_doctor       INT,
    p_id_paciente     INT,
    INOUT p_id_venta  INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_sucursal  INT;
    v_tipo      VARCHAR(10);
    v_costo     NUMERIC(10,2);
    v_stock     INT;
BEGIN
    -- 1. Validar los datos de entrada, antes de escribir nada.
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad debe ser mayor que cero (se recibio %)', p_cantidad;
    END IF;

    SELECT e.id_sucursal INTO v_sucursal
    FROM empleado e
    WHERE e.id_persona = p_id_empleado;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El empleado % no existe', p_id_empleado;
    END IF;

    SELECT m.tipo_venta, m.costo INTO v_tipo, v_costo
    FROM medicamento m
    WHERE m.id_medicamento = p_id_medicamento;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El medicamento % no existe', p_id_medicamento;
    END IF;

    SELECT a.cantidad INTO v_stock
    FROM almacena a
    WHERE a.id_sucursal = v_sucursal
      AND a.id_medicamento = p_id_medicamento
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La sucursal % no almacena el medicamento %', v_sucursal, p_id_medicamento;
    END IF;
    IF v_stock < p_cantidad THEN
        RAISE EXCEPTION 'Existencias insuficientes en la sucursal %: hay % pieza(s) del medicamento % y se pidieron %',
            v_sucursal, v_stock, p_id_medicamento, p_cantidad;
    END IF;

    IF v_tipo = 'Receta' THEN
        IF p_folio IS NULL OR p_id_doctor IS NULL OR p_id_paciente IS NULL THEN
            RAISE EXCEPTION 'El medicamento % se vende con receta: indique folio, doctor y paciente', p_id_medicamento;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM doctor d WHERE d.id_persona = p_id_doctor) THEN
            RAISE EXCEPTION 'El doctor % no existe', p_id_doctor;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM paciente p WHERE p.id_persona = p_id_paciente) THEN
            RAISE EXCEPTION 'El paciente % no existe', p_id_paciente;
        END IF;
    END IF;

    -- 2. Escribir. El candado evita que dos llamadas simultaneas tomen el mismo id.
    PERFORM pg_advisory_xact_lock(9001);
    SELECT COALESCE(MAX(v.id_venta), 0) + 1 INTO p_id_venta FROM venta v;

    INSERT INTO venta (id_venta, fecha, id_empleado)
    VALUES (p_id_venta, CURRENT_TIMESTAMP, p_id_empleado);

    -- Esta insercion activa trg_detalle_no_caducado (rechaza medicamentos caducados)
    -- y trg_detalle_stock (descuenta las existencias de la sucursal).
    INSERT INTO detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario)
    VALUES (p_id_venta, 1, p_id_medicamento, p_cantidad, v_costo);

    IF v_tipo = 'Receta' THEN
        BEGIN
            INSERT INTO receta (folio, id_venta, id_doctor, id_paciente, fecha_emision)
            VALUES (p_folio, p_id_venta, p_id_doctor, p_id_paciente, CURRENT_DATE);
        EXCEPTION WHEN unique_violation THEN
            RAISE EXCEPTION 'El folio de receta % ya existe', p_folio;
        END;
    END IF;
END;
$$;

-- ----------------------------------------------------------------------------
-- PROCEDIMIENTO 2: recibir una orden de reposicion enviada por el proveedor.
-- Toca: orden_reposicion (estado) y almacena (suma las piezas recibidas).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_recibir_orden(p_id_orden INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_orden  orden_reposicion%ROWTYPE;
BEGIN
    SELECT * INTO v_orden
    FROM orden_reposicion
    WHERE id_orden = p_id_orden
    FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La orden de reposicion % no existe', p_id_orden;
    END IF;

    IF v_orden.estado <> 'Enviada' THEN
        RAISE EXCEPTION 'La orden % esta en estado %; solo se pueden recibir ordenes Enviadas',
            p_id_orden, v_orden.estado;
    END IF;

    UPDATE almacena
    SET cantidad = cantidad + v_orden.cantidad_solicitada
    WHERE id_sucursal = v_orden.id_sucursal
      AND id_medicamento = v_orden.id_medicamento;

    UPDATE orden_reposicion
    SET estado = 'Recibida'
    WHERE id_orden = p_id_orden;
END;
$$;
