-- 12. Reunión externa
-- Pregunta: ¿Cuántas ventas ha registrado cada sucursal, incluyendo las que no tienen ninguna?
-- Filas esperadas: 3

SELECT s.nombre AS sucursal, COUNT(v.id_venta) AS ventas
FROM sucursal s
LEFT JOIN empleado e ON e.id_sucursal = s.id_sucursal
LEFT JOIN venta v    ON v.id_empleado = e.id_persona
GROUP BY s.id_sucursal, s.nombre
ORDER BY s.id_sucursal;
