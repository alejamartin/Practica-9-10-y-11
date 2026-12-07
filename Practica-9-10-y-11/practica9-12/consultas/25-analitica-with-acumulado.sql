-- 25. Consulta analítica (WITH y función de ventana)
-- Pregunta: ¿Cuánto se vendió cada día y cuánto lleva acumulado?
-- Filas esperadas: 3

WITH ventas_dia AS (
    SELECT v.fecha::date AS dia,
           SUM(d.cantidad * d.precio_unitario) AS total
    FROM venta v
    JOIN detalle_venta d ON d.id_venta = v.id_venta
    GROUP BY v.fecha::date)
SELECT dia, total,
       SUM(total) OVER (ORDER BY dia) AS acumulado
FROM ventas_dia
ORDER BY dia;
