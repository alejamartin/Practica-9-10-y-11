-- Prueba 4.4-A: rol_aplicacion ya NO puede escribir directo en las tablas (si puede leerlas).
-- Al final se deshace todo.
DO $$
DECLARE
    v_sql       TEXT;
    v_rechazado BOOLEAN;
    v_filas     INT;
BEGIN
    BEGIN
        SET LOCAL ROLE rol_aplicacion;

        SELECT COUNT(*) INTO v_filas FROM venta;
        RAISE NOTICE 'rol_aplicacion SI puede leer: venta tiene % renglones', v_filas;

        FOREACH v_sql IN ARRAY ARRAY[
            'INSERT INTO venta (id_venta, fecha, id_empleado) VALUES (9001, now(), 6)',
            'UPDATE almacena SET cantidad = cantidad + 1 WHERE id_sucursal = 1',
            'DELETE FROM detalle_venta WHERE id_venta = 501',
            'UPDATE orden_reposicion SET estado = ''Cancelada'' WHERE id_orden = 701',
            'INSERT INTO receta (folio, id_venta, id_doctor, id_paciente, fecha_emision) VALUES (''X-1'', 501, 4, 1, now())'
        ]
        LOOP
            v_rechazado := FALSE;
            BEGIN
                EXECUTE v_sql;
            EXCEPTION WHEN insufficient_privilege THEN
                v_rechazado := TRUE;
                RAISE NOTICE 'Rechazado: % -> %', v_sql, SQLERRM;
            END;
            IF NOT v_rechazado THEN
                RAISE EXCEPTION 'FALLO 4.4-A: rol_aplicacion pudo ejecutar: %', v_sql;
            END IF;
        END LOOP;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.4-A: rol_aplicacion no puede escribir directo en venta, almacena, detalle_venta, orden_reposicion ni receta';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
