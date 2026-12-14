-- Prueba 3B: el disparador NO debe cambiar el stock.
-- Se corrige solo el precio de una linea existente (venta 501, linea 1); la cantidad no cambia.
DO $$
DECLARE
    v_antes INT;
    v_despues INT;
BEGIN
    BEGIN
        SELECT cantidad INTO v_antes FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101;

        UPDATE detalle_venta SET precio_unitario = 66.00 WHERE id_venta = 501 AND no_linea = 1;

        SELECT cantidad INTO v_despues FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101;
        IF v_despues <> v_antes THEN
            RAISE EXCEPTION 'FALLO 3B: el stock cambio de % a %', v_antes, v_despues;
        END IF;
        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 3B: corregir el precio no altera el stock (%)', v_antes;
        ELSE
            RAISE;
        END IF;
    END;
END $$;
