-- Prueba 4.4-B: rol_aplicacion SI modifica las tablas, pero solo llamando a los procedimientos
-- (SECURITY DEFINER). rol_consulta no puede llamarlos. Al final se deshace todo.
DO $$
DECLARE
    v_id             INT;
    v_ventas_antes   INT;
    v_ventas_despues INT;
    v_stock_antes    INT;
    v_stock_despues  INT;
    v_stock2_antes   INT;
    v_stock2_despues INT;
    v_estado         TEXT;
    v_rechazado      BOOLEAN;
BEGIN
    BEGIN
        SELECT COUNT(*) INTO v_ventas_antes FROM venta;
        SELECT cantidad INTO v_stock_antes  FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101;
        SELECT cantidad INTO v_stock2_antes FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101;
        RAISE NOTICE 'ANTES:   ventas=% stock(1,101)=% stock(2,101)=%', v_ventas_antes, v_stock_antes, v_stock2_antes;

        -- a) La aplicacion llama a los dos procedimientos.
        SET LOCAL ROLE rol_aplicacion;
        CALL sp_registrar_venta(6, 101, 2, NULL, NULL, NULL, v_id);
        CALL sp_recibir_orden(702);
        RESET ROLE;

        SELECT COUNT(*) INTO v_ventas_despues FROM venta;
        SELECT cantidad INTO v_stock_despues  FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101;
        SELECT cantidad INTO v_stock2_despues FROM almacena WHERE id_sucursal = 2 AND id_medicamento = 101;
        SELECT estado INTO v_estado FROM orden_reposicion WHERE id_orden = 702;
        RAISE NOTICE 'DESPUES: ventas=% stock(1,101)=% stock(2,101)=% orden702=%',
                     v_ventas_despues, v_stock_despues, v_stock2_despues, v_estado;
        IF v_ventas_despues <> v_ventas_antes + 1
           OR v_stock_despues <> v_stock_antes - 2
           OR v_stock2_despues <> v_stock2_antes + 50
           OR v_estado <> 'Recibida' THEN
            RAISE EXCEPTION 'FALLO 4.4-B: los procedimientos no produjeron el cambio esperado';
        END IF;
        RAISE NOTICE 'rol_aplicacion registro la venta % y recibio la orden 702 sin escribir directo en las tablas', v_id;

        -- b) Otro rol no puede llamar al procedimiento (EXECUTE ya no llega a PUBLIC).
        SET LOCAL ROLE rol_consulta;
        v_rechazado := FALSE;
        BEGIN
            CALL sp_recibir_orden(703);
        EXCEPTION WHEN insufficient_privilege THEN
            v_rechazado := TRUE;
            RAISE NOTICE 'Rechazado CALL de rol_consulta: %', SQLERRM;
        END;
        IF NOT v_rechazado THEN
            RAISE EXCEPTION 'FALLO 4.4-B: rol_consulta pudo llamar a sp_recibir_orden';
        END IF;
        RESET ROLE;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.4-B: rol_aplicacion modifica la base solo por procedimientos; rol_consulta no puede llamarlos';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
