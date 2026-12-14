-- Cinco consultas del equipo, adaptadas a SQLite. Cada seccion empieza con "-- @".
-- @ 03 (LIKE) - sin cambios
SELECT id_medicamento, nombre
FROM medicamento
WHERE nombre LIKE '%cilina%';

-- @ 12 (reunion externa) - sin cambios
SELECT s.nombre AS sucursal, COUNT(v.id_venta) AS ventas
FROM sucursal s
LEFT JOIN empleado e ON e.id_sucursal = s.id_sucursal
LEFT JOIN venta v    ON v.id_empleado = e.id_persona
GROUP BY s.id_sucursal, s.nombre
ORDER BY s.id_sucursal;

-- @ 15 (UNION) - sin cambios
SELECT telefono FROM persona
UNION
SELECT telefono FROM telefono_proveedor
ORDER BY telefono;

-- @ 22 (EXISTS correlacionada) - sin cambios
SELECT e.id_persona, e.puesto
FROM empleado e
WHERE EXISTS (
    SELECT 1
    FROM venta v
    JOIN receta r ON r.id_venta = v.id_venta
    WHERE v.id_empleado = e.id_persona)
ORDER BY e.id_persona;

-- @ 25 (WITH + ventana) - CAMBIO: v.fecha::date se reemplaza por date(v.fecha)
WITH ventas_dia AS (
    SELECT date(v.fecha) AS dia,
           SUM(d.cantidad * d.precio_unitario) AS total
    FROM venta v
    JOIN detalle_venta d ON d.id_venta = v.id_venta
    GROUP BY date(v.fecha))
SELECT dia, total,
       SUM(total) OVER (ORDER BY dia) AS acumulado
FROM ventas_dia
ORDER BY dia;
