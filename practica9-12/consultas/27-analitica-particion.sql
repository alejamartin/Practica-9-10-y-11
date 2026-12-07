-- 27. Consulta analítica (ventana con PARTITION BY)
-- Pregunta: ¿Cuánto más caro compramos cada medicamento a cada proveedor frente al proveedor más barato de ese mismo medicamento?
-- Filas esperadas: 7

SELECT s.id_medicamento, p.nombre AS proveedor, s.precio_compra,
       MIN(s.precio_compra) OVER (PARTITION BY s.id_medicamento) AS precio_minimo,
       s.precio_compra - MIN(s.precio_compra)
           OVER (PARTITION BY s.id_medicamento) AS diferencia
FROM suministra s
JOIN proveedor p ON p.id_proveedor = s.id_proveedor
ORDER BY s.id_medicamento, s.precio_compra;
