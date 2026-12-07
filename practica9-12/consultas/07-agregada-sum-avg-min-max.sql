-- 07. Funciones agregadas (SUM, AVG, MIN, MAX)
-- Pregunta: ¿Cuánto se ha vendido en total y cuál es el precio unitario promedio, mínimo y máximo de las líneas de venta?
-- Filas esperadas: 1

SELECT SUM(cantidad * precio_unitario)  AS total_vendido,
       ROUND(AVG(precio_unitario), 2)   AS precio_promedio,
       MIN(precio_unitario)             AS precio_minimo,
       MAX(precio_unitario)             AS precio_maximo
FROM detalle_venta;
