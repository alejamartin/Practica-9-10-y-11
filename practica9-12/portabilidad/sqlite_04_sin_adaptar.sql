-- Lo que pasa SIN adaptar (cada seccion empieza con "-- @"). Se ejecuta aparte para ver el error o la diferencia.
-- @ 25 tal como esta en PostgreSQL (::date)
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

-- @ 25 con el cast estandar CAST(... AS DATE): NO da error, pero el resultado es otro
WITH ventas_dia AS (
    SELECT CAST(v.fecha AS DATE) AS dia,
           SUM(d.cantidad * d.precio_unitario) AS total
    FROM venta v
    JOIN detalle_venta d ON d.id_venta = v.id_venta
    GROUP BY CAST(v.fecha AS DATE))
SELECT dia, total,
       SUM(total) OVER (ORDER BY dia) AS acumulado
FROM ventas_dia
ORDER BY dia;

-- @ 03 con el patron en MAYUSCULAS: PostgreSQL devuelve 0 filas (LIKE distingue mayusculas)
SELECT id_medicamento, nombre
FROM medicamento
WHERE nombre LIKE '%CILINA%';
