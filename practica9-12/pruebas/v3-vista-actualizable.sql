-- Prueba 2.2-3: v_medicamento_libre SI es actualizable; v_venta_total (agrupada) NO.
-- Al final se deshace todo.
DO $$
DECLARE
    v_upd_libre   TEXT;
    v_upd_total   TEXT;
    v_antes       NUMERIC;
    v_despues     NUMERIC;
    v_filas       INT;
    v_rechazado   BOOLEAN;
BEGIN
    BEGIN
        SELECT is_updatable INTO v_upd_libre FROM information_schema.views
        WHERE table_schema = 'public' AND table_name = 'v_medicamento_libre';
        SELECT is_updatable INTO v_upd_total FROM information_schema.views
        WHERE table_schema = 'public' AND table_name = 'v_venta_total';
        RAISE NOTICE 'is_updatable: v_medicamento_libre=%  v_venta_total=%', v_upd_libre, v_upd_total;
        IF v_upd_libre IS DISTINCT FROM 'YES' OR v_upd_total IS DISTINCT FROM 'NO' THEN
            RAISE EXCEPTION 'FALLO 2.2-3a: is_updatable inesperado (%, %)', v_upd_libre, v_upd_total;
        END IF;

        -- b) UPDATE a traves de la vista: cambia la tabla medicamento.
        SELECT costo INTO v_antes FROM medicamento WHERE id_medicamento = 101;
        UPDATE v_medicamento_libre SET costo = costo + 5 WHERE id_medicamento = 101;
        GET DIAGNOSTICS v_filas = ROW_COUNT;
        SELECT costo INTO v_despues FROM medicamento WHERE id_medicamento = 101;
        RAISE NOTICE 'UPDATE por la vista: % renglon(es); costo del medicamento 101: % -> %', v_filas, v_antes, v_despues;
        IF v_filas <> 1 OR v_despues <> v_antes + 5 THEN
            RAISE EXCEPTION 'FALLO 2.2-3b: el UPDATE por la vista no cambio la tabla base';
        END IF;

        -- c) Un medicamento de receta (102) no es visible en la vista: 0 renglones.
        UPDATE v_medicamento_libre SET costo = costo + 5 WHERE id_medicamento = 102;
        GET DIAGNOSTICS v_filas = ROW_COUNT;
        RAISE NOTICE 'UPDATE sobre un medicamento de receta por la vista: % renglon(es)', v_filas;
        IF v_filas <> 0 THEN
            RAISE EXCEPTION 'FALLO 2.2-3c: la vista dejo modificar un medicamento fuera de su filtro';
        END IF;

        -- d) WITH CHECK OPTION: no se puede sacar un renglon del filtro.
        v_rechazado := FALSE;
        BEGIN
            UPDATE v_medicamento_libre SET tipo_venta = 'Receta' WHERE id_medicamento = 101;
        EXCEPTION WHEN SQLSTATE '44000' THEN
            v_rechazado := TRUE;
            RAISE NOTICE 'Rechazado por WITH CHECK OPTION: %', SQLERRM;
        END;
        IF NOT v_rechazado THEN
            RAISE EXCEPTION 'FALLO 2.2-3d: WITH CHECK OPTION no impidio el cambio';
        END IF;

        -- e) La vista agrupada rechaza el UPDATE.
        v_rechazado := FALSE;
        BEGIN
            UPDATE v_venta_total SET total = 0 WHERE id_venta = 501;
        EXCEPTION WHEN OTHERS THEN
            v_rechazado := TRUE;
            RAISE NOTICE 'Rechazado UPDATE sobre v_venta_total (SQLSTATE %): %', SQLSTATE, SQLERRM;
        END;
        IF NOT v_rechazado THEN
            RAISE EXCEPTION 'FALLO 2.2-3e: v_venta_total acepto un UPDATE';
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 2.2-3: v_medicamento_libre es actualizable y v_venta_total no';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
