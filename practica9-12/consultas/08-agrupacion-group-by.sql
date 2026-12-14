-- 08. Agrupación (GROUP BY)
-- Pregunta: ¿Cuántas ventas ha realizado cada empleado?
-- Filas esperadas: 3

SELECT id_empleado, COUNT(*) AS ventas
FROM venta
GROUP BY id_empleado
ORDER BY id_empleado;
