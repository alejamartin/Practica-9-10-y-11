-- Prueba 1B: el disparador SI debe actuar (medicamento caducado).
-- Amoxicilina caduca 2026-12-15; la venta es del 2026-12-20.
DO $$
BEGIN
    BEGIN
        INSERT INTO venta (id_venta, fecha, id_empleado) VALUES (906, '2026-12-20 10:00:00', 6);
        INSERT INTO detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario)
        VALUES (906, 1, 102, 1, 145.00);
        RAISE EXCEPTION 'FALLO 1B: el disparador no rechazo la venta';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE 'No se puede vender%' THEN
            RAISE NOTICE 'OK 1B: rechazada con el mensaje: %', SQLERRM;
        ELSE
            RAISE;
        END IF;
    END;
END $$;
