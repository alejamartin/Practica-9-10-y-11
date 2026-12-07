-- ============================================================================
-- MIGRACION 004: DISPARADORES - FARMACIA VITALMED (Practica 12, ejercicio 4.2)
-- Requiere: 001_esquema_base.sql (+ datos) ya ejecutados.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- DISPARADOR 1 (BEFORE, por fila): no vender medicamentos caducados.
-- CHECK no basta: la regla compara medicamento.caducidad con venta.fecha, y un
-- CHECK solo puede mirar columnas de su propia fila.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_rechazar_caducado() RETURNS trigger AS $$
DECLARE
    v_caducidad DATE;
    v_fecha     DATE;
BEGIN
    SELECT m.caducidad INTO v_caducidad
    FROM medicamento m
    WHERE m.id_medicamento = NEW.id_medicamento;

    SELECT v.fecha::date INTO v_fecha
    FROM venta v
    WHERE v.id_venta = NEW.id_venta;

    IF v_caducidad < v_fecha THEN
        RAISE EXCEPTION 'No se puede vender el medicamento %: caduco el % y la venta es del %',
            NEW.id_medicamento, v_caducidad, v_fecha;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_detalle_no_caducado ON detalle_venta;
CREATE TRIGGER trg_detalle_no_caducado
    BEFORE INSERT OR UPDATE OF id_venta, id_medicamento ON detalle_venta
    FOR EACH ROW
    EXECUTE FUNCTION fn_rechazar_caducado();

-- ----------------------------------------------------------------------------
-- DISPARADOR 2 (AFTER, por fila): auditoria de cambios en el catalogo.
-- Registra quien cambio que y cuando. Ninguna restriccion declarativa puede
-- dejar una bitacora.
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS auditoria_medicamento (
    id_auditoria    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operacion       VARCHAR(10)  NOT NULL,
    id_medicamento  INT          NOT NULL,
    usuario         VARCHAR(60)  NOT NULL DEFAULT current_user,
    fecha           TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    antes           JSONB,
    despues         JSONB
);

CREATE OR REPLACE FUNCTION fn_auditar_medicamento() RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria_medicamento (operacion, id_medicamento, antes)
        VALUES (TG_OP, OLD.id_medicamento, to_jsonb(OLD));
        RETURN OLD;
    END IF;

    INSERT INTO auditoria_medicamento (operacion, id_medicamento, antes, despues)
    VALUES (TG_OP, NEW.id_medicamento, to_jsonb(OLD), to_jsonb(NEW));
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_aud_medicamento_upd ON medicamento;
CREATE TRIGGER trg_aud_medicamento_upd
    AFTER UPDATE ON medicamento
    FOR EACH ROW
    WHEN (OLD.* IS DISTINCT FROM NEW.*)
    EXECUTE FUNCTION fn_auditar_medicamento();

DROP TRIGGER IF EXISTS trg_aud_medicamento_del ON medicamento;
CREATE TRIGGER trg_aud_medicamento_del
    AFTER DELETE ON medicamento
    FOR EACH ROW
    EXECUTE FUNCTION fn_auditar_medicamento();

-- ----------------------------------------------------------------------------
-- DISPARADOR 3 (AFTER, por fila): dato derivado almacena.cantidad.
-- Cada linea de venta descuenta existencias en la sucursal del empleado que
-- vendio; al borrar o corregir la linea, se devuelven.
-- Se guarda en vez de calcularse porque la cantidad inicial de cada sucursal
-- no se puede reconstruir a partir de las ventas (no hay tabla de entradas).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_actualizar_stock() RETURNS trigger AS $$
DECLARE
    v_sucursal INT;
BEGIN
    IF TG_OP IN ('DELETE', 'UPDATE') THEN
        SELECT e.id_sucursal INTO v_sucursal
        FROM venta v
        JOIN empleado e ON e.id_persona = v.id_empleado
        WHERE v.id_venta = OLD.id_venta;

        UPDATE almacena
        SET cantidad = cantidad + OLD.cantidad
        WHERE id_sucursal = v_sucursal
          AND id_medicamento = OLD.id_medicamento;
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        SELECT e.id_sucursal INTO v_sucursal
        FROM venta v
        JOIN empleado e ON e.id_persona = v.id_empleado
        WHERE v.id_venta = NEW.id_venta;

        UPDATE almacena
        SET cantidad = cantidad - NEW.cantidad
        WHERE id_sucursal = v_sucursal
          AND id_medicamento = NEW.id_medicamento;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'La sucursal % no almacena el medicamento %',
                v_sucursal, NEW.id_medicamento;
        END IF;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_detalle_stock ON detalle_venta;
CREATE TRIGGER trg_detalle_stock
    AFTER INSERT OR UPDATE OR DELETE ON detalle_venta
    FOR EACH ROW
    EXECUTE FUNCTION fn_actualizar_stock();
