-- 10. Agrupación (GROUP BY sobre varias tablas)
-- Pregunta: ¿Cuánto ha vendido cada sucursal, según la sucursal donde trabaja el empleado que hizo la venta?
-- Filas esperadas: 2

SELECT s.nombre AS sucursal,
       SUM(d.cantidad * d.precio_unitario) AS total_vendido
FROM sucursal s
JOIN empleado e       ON e.id_sucursal = s.id_sucursal
JOIN venta v          ON v.id_empleado = e.id_persona
JOIN detalle_venta d  ON d.id_venta = v.id_venta
GROUP BY s.nombre
ORDER BY total_vendido DESC;
