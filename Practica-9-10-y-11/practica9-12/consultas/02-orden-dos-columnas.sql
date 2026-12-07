-- 02. Proyección, duplicados y orden
-- Pregunta: ¿Cómo se ordena el catálogo por tipo de venta y, dentro de cada tipo, del medicamento más caro al más barato?
-- Filas esperadas: 5

SELECT tipo_venta, nombre, marca, costo
FROM medicamento
ORDER BY tipo_venta ASC, costo DESC;
