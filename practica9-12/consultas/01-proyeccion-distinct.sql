-- 01. Proyección, duplicados y orden
-- Pregunta: ¿Qué medicamentos distintos se han vendido alguna vez?
-- Filas esperadas: 5

SELECT DISTINCT id_medicamento
FROM detalle_venta
ORDER BY id_medicamento;
