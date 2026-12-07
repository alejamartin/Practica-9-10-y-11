-- 26. Consulta analítica (RANK)
-- Pregunta: ¿Cómo se clasifican los medicamentos según las piezas vendidas?
-- Filas esperadas: 5

SELECT m.nombre, SUM(d.cantidad) AS piezas,
       RANK() OVER (ORDER BY SUM(d.cantidad) DESC) AS lugar
FROM medicamento m
JOIN detalle_venta d ON d.id_medicamento = m.id_medicamento
GROUP BY m.id_medicamento, m.nombre
ORDER BY lugar, m.nombre;
