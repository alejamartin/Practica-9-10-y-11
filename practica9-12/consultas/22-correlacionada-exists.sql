-- 22. Subconsulta correlacionada (EXISTS)
-- Pregunta: ¿Qué empleados han atendido alguna venta con receta?
-- Filas esperadas: 2

SELECT e.id_persona, e.puesto
FROM empleado e
WHERE EXISTS (
    SELECT 1
    FROM venta v
    JOIN receta r ON r.id_venta = v.id_venta
    WHERE v.id_empleado = e.id_persona)
ORDER BY e.id_persona;
