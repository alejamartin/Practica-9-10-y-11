-- Prueba 4.3-D: llamadas RECHAZADAS a sp_recibir_orden.
--   1) orden 701: esta Pendiente, todavia no fue enviada.
--   2) orden 999: no existe.
--   3) orden 702 recibida dos veces: la segunda se rechaza y el stock solo sube una vez.
DO $$
DECLARE
    v_antes      TEXT;
    v_despues    TEXT;
    v_rechazada  BOOLEAN;
    v_mensaje    TEXT;
BEGIN
    BEGIN
        SELECT format('orden701=%s orden702=%s stock(2,101)=%s',
               (SELECT estado FROM orden_reposicion WHERE id_orden = 701),
               (SELECT estado FROM orden_reposicion WHERE id_orden = 702),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101)) INTO v_antes;
        RAISE NOTICE 'ANTES:     %', v_antes;

        -- Rechazo 1
        v_rechazada := FALSE;
        BEGIN
            CALL sp_recibir_orden(701);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: se recibio una orden Pendiente';
        END IF;
        RAISE NOTICE 'Rechazo 1: %', v_mensaje;

        -- Rechazo 2
        v_rechazada := FALSE;
        BEGIN
            CALL sp_recibir_orden(999);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: se recibio una orden inexistente';
        END IF;
        RAISE NOTICE 'Rechazo 2: %', v_mensaje;

        SELECT format('orden701=%s orden702=%s stock(2,101)=%s',
               (SELECT estado FROM orden_reposicion WHERE id_orden = 701),
               (SELECT estado FROM orden_reposicion WHERE id_orden = 702),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101)) INTO v_despues;
        RAISE NOTICE 'DESPUES de los rechazos 1 y 2: %', v_despues;
        IF v_despues <> v_antes THEN
            RAISE EXCEPTION 'FALLO: los rechazos dejaron cambios en la base';
        END IF;

        -- Rechazo 3: recibir la misma orden dos veces
        CALL sp_recibir_orden(702);
        v_rechazada := FALSE;
        BEGIN
            CALL sp_recibir_orden(702);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: se recibio dos veces la misma orden';
        END IF;
        RAISE NOTICE 'Rechazo 3: %', v_mensaje;

        SELECT format('orden701=%s orden702=%s stock(2,101)=%s',
               (SELECT estado FROM orden_reposicion WHERE id_orden = 701),
               (SELECT estado FROM orden_reposicion WHERE id_orden = 702),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101)) INTO v_despues;
        RAISE NOTICE 'DESPUES de recibir 702 y reintentar: %', v_despues;
        IF v_despues <> 'orden701=Pendiente orden702=Recibida stock(2,101)=62' THEN
            RAISE EXCEPTION 'FALLO: el stock debia subir una sola vez: %', v_despues;
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.3-D: las tres llamadas fueron rechazadas y el stock solo subio una vez';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
