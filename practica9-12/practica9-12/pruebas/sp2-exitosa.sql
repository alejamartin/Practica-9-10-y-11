-- Prueba 4.3-C: llamada EXITOSA a sp_recibir_orden (orden 702, Enviada, 50 piezas de Paracetamol para la sucursal 2).
-- Al final se deshace todo.
DO $$
DECLARE
    v_antes    TEXT;
    v_despues  TEXT;
BEGIN
    BEGIN
        SELECT format('orden701=%s orden702=%s stock(2,101)=%s',
               (SELECT estado FROM orden_reposicion WHERE id_orden = 701),
               (SELECT estado FROM orden_reposicion WHERE id_orden = 702),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101)) INTO v_antes;
        RAISE NOTICE 'ANTES:   %', v_antes;

        CALL sp_recibir_orden(702);

        SELECT format('orden701=%s orden702=%s stock(2,101)=%s',
               (SELECT estado FROM orden_reposicion WHERE id_orden = 701),
               (SELECT estado FROM orden_reposicion WHERE id_orden = 702),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101)) INTO v_despues;
        RAISE NOTICE 'DESPUES: %', v_despues;
        IF v_despues <> 'orden701=Pendiente orden702=Recibida stock(2,101)=62' THEN
            RAISE EXCEPTION 'FALLO: resultado inesperado tras recibir la orden 702: %', v_despues;
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.3-C: la orden quedo Recibida y el stock paso de 12 a 62';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
