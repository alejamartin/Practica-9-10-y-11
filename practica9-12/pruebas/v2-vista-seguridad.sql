-- Prueba 2.2-2: rol_consulta lee la vista de seguridad pero NO la tabla original.
-- Al final se deshace todo (el cambio de rol tambien).
DO $$
DECLARE
    v_filas     INT;
    v_rechazado BOOLEAN;
BEGIN
    BEGIN
        SET LOCAL ROLE rol_consulta;

        -- a) Lectura de la vista: permitida.
        SELECT COUNT(*) INTO v_filas FROM v_empleado_publico;
        RAISE NOTICE 'rol_consulta lee v_empleado_publico: % renglones', v_filas;
        IF v_filas = 0 THEN
            RAISE EXCEPTION 'FALLO 2.2-2a: rol_consulta no pudo leer la vista';
        END IF;

        -- b) Lectura de la tabla original: debe ser rechazada.
        v_rechazado := FALSE;
        BEGIN
            PERFORM contrasena FROM empleado;
        EXCEPTION WHEN insufficient_privilege THEN
            v_rechazado := TRUE;
            RAISE NOTICE 'Rechazado SELECT sobre empleado: %', SQLERRM;
        END;
        IF NOT v_rechazado THEN
            RAISE EXCEPTION 'FALLO 2.2-2b: rol_consulta pudo leer la tabla empleado';
        END IF;

        -- c) La columna sensible no existe en la vista.
        v_rechazado := FALSE;
        BEGIN
            PERFORM contrasena FROM v_empleado_publico;
        EXCEPTION WHEN SQLSTATE '42703' THEN
            v_rechazado := TRUE;
            RAISE NOTICE 'La vista no tiene la columna contrasena: %', SQLERRM;
        END;
        IF NOT v_rechazado THEN
            RAISE EXCEPTION 'FALLO 2.2-2c: la vista expone la columna contrasena';
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 2.2-2: rol_consulta lee la vista, no puede leer empleado y no ve la contrasena';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
