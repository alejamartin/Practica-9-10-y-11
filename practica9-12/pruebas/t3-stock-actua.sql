-- Prueba 3A: el disparador SI debe actuar.
-- Sucursal 1 (empleado 6) vende 4 piezas de Ibuprofeno (103); stock inicial 30.
DO $$
DECLARE
    v_inicial INT;
    v_tras_venta INT;
    v_tras_baja INT;
BEGIN
    BEGIN
        SELECT cantidad INTO v_inicial FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 103;

        INSERT INTO venta (id_venta, fecha, id_empleado) VALUES (907, '2026-12-06 11:00:00', 6);
        INSERT INTO detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario)
        VALUES (907, 1, 103, 4, 92.00);

        SELECT cantidad INTO v_tras_venta FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 103;
        IF v_tras_venta <> v_inicial - 4 THEN
            RAISE EXCEPTION 'FALLO 3A: tras la venta se esperaba % y hay %', v_inicial - 4, v_tras_venta;
        END IF;

        DELETE FROM detalle_venta WHERE id_venta = 907 AND no_linea = 1;

        SELECT cantidad INTO v_tras_baja FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 103;
        IF v_tras_baja <> v_inicial THEN
            RAISE EXCEPTION 'FALLO 3A: tras la baja se esperaba % y hay %', v_inicial, v_tras_baja;
        END IF;

        RAISE NOTICE 'Stock de 103 en sucursal 1: inicial=%, tras la venta=%, tras la baja=%',
            v_inicial, v_tras_venta, v_tras_baja;
        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 3A: el stock baja con la venta y se recupera con la baja';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
