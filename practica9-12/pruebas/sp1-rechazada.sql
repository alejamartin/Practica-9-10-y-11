-- Prueba 4.3-B: tres llamadas RECHAZADAS a sp_registrar_venta.
-- Despues de cada rechazo, los conteos deben ser identicos a los de antes: la base queda como estaba.
-- La tercera falla DESPUES de haber insertado la venta y el detalle (folio repetido),
-- asi que demuestra que el gestor deshace lo ya escrito.
DO $$
DECLARE
    v_antes      TEXT;
    v_despues    TEXT;
    v_id         INT;
    v_rechazada  BOOLEAN;
    v_mensaje    TEXT;
BEGIN
    BEGIN
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_antes;
        RAISE NOTICE 'ANTES:     %', v_antes;

        -- Rechazo 1: existencias insuficientes (se piden 50 y hay 45)
        v_rechazada := FALSE;
        BEGIN
            CALL sp_registrar_venta(6, 101, 50, NULL, NULL, NULL, v_id);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: no se rechazo la venta por existencias insuficientes';
        END IF;
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_despues;
        RAISE NOTICE 'Rechazo 1: %', v_mensaje;
        RAISE NOTICE 'DESPUES 1: %', v_despues;
        IF v_despues <> v_antes THEN
            RAISE EXCEPTION 'FALLO: el rechazo 1 dejo cambios en la base';
        END IF;

        -- Rechazo 2: medicamento de receta sin folio, doctor ni paciente
        v_rechazada := FALSE;
        BEGIN
            CALL sp_registrar_venta(6, 102, 1, NULL, NULL, NULL, v_id);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: no se rechazo la venta con receta incompleta';
        END IF;
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_despues;
        RAISE NOTICE 'Rechazo 2: %', v_mensaje;
        RAISE NOTICE 'DESPUES 2: %', v_despues;
        IF v_despues <> v_antes THEN
            RAISE EXCEPTION 'FALLO: el rechazo 2 dejo cambios en la base';
        END IF;

        -- Rechazo 3: folio REC-9001 ya existe; falla al final, con venta y detalle ya insertados
        v_rechazada := FALSE;
        BEGIN
            CALL sp_registrar_venta(6, 102, 1, 'REC-9001', 4, 1, v_id);
        EXCEPTION WHEN OTHERS THEN
            v_rechazada := TRUE;
            v_mensaje := SQLERRM;
        END;
        IF NOT v_rechazada THEN
            RAISE EXCEPTION 'FALLO: no se rechazo la venta con folio repetido';
        END IF;
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_despues;
        RAISE NOTICE 'Rechazo 3: %', v_mensaje;
        RAISE NOTICE 'DESPUES 3: %', v_despues;
        IF v_despues <> v_antes THEN
            RAISE EXCEPTION 'FALLO: el rechazo 3 dejo cambios en la base';
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.3-B: las tres llamadas fueron rechazadas y la base quedo igual que antes';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
