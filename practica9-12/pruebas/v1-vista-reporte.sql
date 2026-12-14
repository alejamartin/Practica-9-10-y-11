-- Prueba 2.2-1: la vista de reporte (reunion de 6 tablas) devuelve lo mismo que la consulta larga.
DO $$
DECLARE
    v_filas_vista    INT;
    v_importe_vista  NUMERIC;
    v_filas_directo  INT;
    v_importe_directo NUMERIC;
BEGIN
    SELECT COUNT(*), COALESCE(SUM(importe), 0)
      INTO v_filas_vista, v_importe_vista
    FROM v_reporte_ventas;

    SELECT COUNT(*), COALESCE(SUM(dv.cantidad * dv.precio_unitario), 0)
      INTO v_filas_directo, v_importe_directo
    FROM venta v
    JOIN detalle_venta dv ON dv.id_venta      = v.id_venta
    JOIN medicamento   m  ON m.id_medicamento = dv.id_medicamento
    JOIN empleado      e  ON e.id_persona     = v.id_empleado
    JOIN persona       p  ON p.id_persona     = e.id_persona
    JOIN sucursal      s  ON s.id_sucursal    = e.id_sucursal;

    RAISE NOTICE 'Vista:            % renglones, importe total %', v_filas_vista, v_importe_vista;
    RAISE NOTICE 'Consulta directa: % renglones, importe total %', v_filas_directo, v_importe_directo;

    IF v_filas_vista = 0 OR v_filas_vista <> v_filas_directo OR v_importe_vista <> v_importe_directo THEN
        RAISE EXCEPTION 'FALLO 2.2-1: la vista y la consulta directa no coinciden';
    END IF;
    RAISE NOTICE 'OK 2.2-1: la vista v_reporte_ventas coincide con la reunion de 6 tablas';
END $$;

SELECT id_venta, sucursal, empleado, medicamento, cantidad, importe
FROM v_reporte_ventas
ORDER BY id_venta, medicamento
LIMIT 4;
