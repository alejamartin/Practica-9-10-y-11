-- 19. Subconsulta en WHERE (ALL)
-- Pregunta: ¿Qué medicamentos cuestan menos que todos los medicamentos de receta?
-- Filas esperadas: 3

SELECT id_medicamento, nombre, costo
FROM medicamento
WHERE costo < ALL (SELECT costo FROM medicamento WHERE tipo_venta = 'Receta')
ORDER BY id_medicamento;
