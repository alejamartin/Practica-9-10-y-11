-- 09. Agrupación (GROUP BY con HAVING)
-- Pregunta: ¿Qué medicamentos se han vendido en 3 piezas o más en total?
-- Filas esperadas: 2

SELECT id_medicamento, SUM(cantidad) AS piezas
FROM detalle_venta
GROUP BY id_medicamento
HAVING SUM(cantidad) >= 3
ORDER BY id_medicamento;
