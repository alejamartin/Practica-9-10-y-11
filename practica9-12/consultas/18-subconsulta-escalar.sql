-- 18. Subconsulta en WHERE (una sola fila)
-- Pregunta: ¿Qué medicamentos cuestan más que el costo promedio del catálogo?
-- Filas esperadas: 2

SELECT id_medicamento, nombre, costo
FROM medicamento
WHERE costo > (SELECT AVG(costo) FROM medicamento)
ORDER BY id_medicamento;
