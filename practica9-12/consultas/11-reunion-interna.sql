-- 11. Reunión interna
-- Pregunta: ¿Qué órdenes de reposición existen y de qué medicamento y estado son?
-- Filas esperadas: 3

SELECT o.id_orden, m.nombre AS medicamento, o.estado
FROM medicamento m
JOIN orden_reposicion o ON o.id_medicamento = m.id_medicamento
ORDER BY o.id_orden;
