-- Prueba 2B: el disparador NO debe actuar (UPDATE que no cambia ningun valor).
DO $$
DECLARE
    n_antes INT;
    n_despues INT;
BEGIN
    BEGIN
        SELECT COUNT(*) INTO n_antes FROM auditoria_medicamento WHERE id_medicamento = 101;

        UPDATE medicamento SET costo = costo WHERE id_medicamento = 101;

        SELECT COUNT(*) INTO n_despues FROM auditoria_medicamento WHERE id_medicamento = 101;
        IF n_despues <> n_antes THEN
            RAISE EXCEPTION 'FALLO 2B: se registro auditoria aunque no cambio nada';
        END IF;
        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 2B: un UPDATE sin cambios no genera auditoria';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
