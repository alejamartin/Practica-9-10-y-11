-- Prueba 1A: el disparador NO debe actuar (medicamento vigente).
-- Venta del 2026-12-06 con Paracetamol (caduca 2027-08-30). Al final se deshace todo.
DO $$
BEGIN
    BEGIN
        INSERT INTO venta (id_venta, fecha, id_empleado) VALUES (905, '2026-12-06 10:00:00', 6);
        INSERT INTO detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario)
        VALUES (905, 1, 101, 2, 65.00);
        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 1A: la venta con medicamento vigente fue aceptada';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
