-- Prueba 2A: el disparador SI debe actuar (cambia el costo del Paracetamol).
DO $$
DECLARE
    n_antes INT;
    n_despues INT;
    v_usuario TEXT;
    v_costo_antes TEXT;
    v_costo_despues TEXT;
BEGIN
    BEGIN
        SELECT COUNT(*) INTO n_antes FROM auditoria_medicamento WHERE id_medicamento = 101;

        UPDATE medicamento SET costo = 70.00 WHERE id_medicamento = 101;

        SELECT COUNT(*) INTO n_despues FROM auditoria_medicamento WHERE id_medicamento = 101;
        IF n_despues <> n_antes + 1 THEN
            RAISE EXCEPTION 'FALLO 2A: se esperaba 1 renglon nuevo de auditoria y hubo %', n_despues - n_antes;
        END IF;

        SELECT usuario, antes->>'costo', despues->>'costo'
        INTO v_usuario, v_costo_antes, v_costo_despues
        FROM auditoria_medicamento
        WHERE id_medicamento = 101
        ORDER BY id_auditoria DESC LIMIT 1;

        RAISE NOTICE 'Auditoria: usuario=%, costo antes=%, costo despues=%',
            v_usuario, v_costo_antes, v_costo_despues;
        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 2A: el cambio quedo registrado en auditoria_medicamento';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
