-- 17. Subconsulta en WHERE (IN, varias filas)
-- Pregunta: ¿Qué medicamentos se han vendido en ventas que tuvieron receta?
-- Filas esperadas: 3

SELECT id_medicamento, nombre
FROM medicamento
WHERE id_medicamento IN (
    SELECT d.id_medicamento
    FROM detalle_venta d
    WHERE d.id_venta IN (SELECT id_venta FROM receta))
ORDER BY id_medicamento;
