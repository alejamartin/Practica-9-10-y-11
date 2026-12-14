-- 20. Subconsulta en FROM (tabla derivada)
-- Pregunta: ¿Cuál es el ticket promedio de las ventas de cada empleado?
-- Filas esperadas: 3

SELECT t.id_empleado, ROUND(AVG(t.total_venta), 2) AS ticket_promedio
FROM (
    SELECT v.id_venta, v.id_empleado,
           SUM(d.cantidad * d.precio_unitario) AS total_venta
    FROM venta v
    JOIN detalle_venta d ON d.id_venta = v.id_venta
    GROUP BY v.id_venta, v.id_empleado) t
GROUP BY t.id_empleado
ORDER BY t.id_empleado;
