-- Prueba 4.3-A: dos llamadas EXITOSAS a sp_registrar_venta (sin receta y con receta).
-- Muestra los conteos antes y despues de cada llamada. Al final se deshace todo.
-- Nota: la llamada con receta usa Amoxicilina (caduca 2026-12-15); despues de esa
-- fecha el disparador de caducidad la rechazaria.
DO $$
DECLARE
    v_antes    TEXT;
    v_despues  TEXT;
    v_id       INT;
BEGIN
    BEGIN
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_antes;
        RAISE NOTICE 'ANTES:             %', v_antes;

        -- Llamada 1: medicamento de venta libre (3 piezas de Paracetamol, empleado 6, sucursal 1)
        CALL sp_registrar_venta(6, 101, 3, NULL, NULL, NULL, v_id);
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_despues;
        RAISE NOTICE 'Venta libre creada con id=%', v_id;
        RAISE NOTICE 'DESPUES (libre):   %', v_despues;
        IF v_despues <> 'ventas=5 detalles=7 recetas=2 stock(1,101)=42 stock(1,102)=8' THEN
            RAISE EXCEPTION 'FALLO: conteos inesperados tras la venta libre: %', v_despues;
        END IF;

        -- Llamada 2: medicamento de receta (1 pieza de Amoxicilina con folio, doctor 4 y paciente 1)
        CALL sp_registrar_venta(6, 102, 1, 'REC-9100', 4, 1, v_id);
        SELECT format('ventas=%s detalles=%s recetas=%s stock(1,101)=%s stock(1,102)=%s',
               (SELECT COUNT(*) FROM venta),
               (SELECT COUNT(*) FROM detalle_venta),
               (SELECT COUNT(*) FROM receta),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 101),
               (SELECT cantidad FROM almacena WHERE id_sucursal = 1 AND id_medicamento = 102)) INTO v_despues;
        RAISE NOTICE 'Venta con receta creada con id=%', v_id;
        RAISE NOTICE 'DESPUES (receta):  %', v_despues;
        IF v_despues <> 'ventas=6 detalles=8 recetas=3 stock(1,101)=42 stock(1,102)=7' THEN
            RAISE EXCEPTION 'FALLO: conteos inesperados tras la venta con receta: %', v_despues;
        END IF;

        RAISE EXCEPTION 'PRUEBA_OK_DESHACER';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM = 'PRUEBA_OK_DESHACER' THEN
            RAISE NOTICE 'OK 4.3-A: las dos ventas se registraron y los conteos cambiaron como se esperaba';
        ELSE
            RAISE;
        END IF;
    END;
END $$;
