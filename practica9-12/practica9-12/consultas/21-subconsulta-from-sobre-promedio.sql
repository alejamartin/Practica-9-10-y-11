-- 21. Subconsulta en FROM (tabla derivada)
-- Pregunta: ¿Qué ventas superan el ticket promedio de la farmacia?
-- Filas esperadas: 1

SELECT t.id_venta, t.total_venta
FROM (SELECT id_venta, SUM(cantidad * precio_unitario) AS total_venta
      FROM detalle_venta
      GROUP BY id_venta) t
WHERE t.total_venta > (
    SELECT AVG(x.total_venta)
    FROM (SELECT SUM(cantidad * precio_unitario) AS total_venta
          FROM detalle_venta
          GROUP BY id_venta) x)
ORDER BY t.id_venta;
