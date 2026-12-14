-- 14. Reunión de tres o más tablas
-- Pregunta: ¿Qué se pidió en cada orden de reposición: sucursal, medicamento, proveedor, cantidad y estado?
-- Filas esperadas: 3

SELECT o.id_orden, s.nombre AS sucursal, m.nombre AS medicamento,
       p.nombre AS proveedor, o.cantidad_solicitada, o.estado
FROM orden_reposicion o
JOIN sucursal s    ON s.id_sucursal = o.id_sucursal
JOIN medicamento m ON m.id_medicamento = o.id_medicamento
JOIN proveedor p   ON p.id_proveedor = o.id_proveedor
ORDER BY o.id_orden;
