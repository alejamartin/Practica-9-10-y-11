-- 13. Reunión de una tabla consigo misma
-- Pregunta: ¿Qué parejas de empleados trabajan en la misma sucursal?
-- Filas esperadas: 1

SELECT e1.id_persona AS empleado_1, e1.puesto AS puesto_1,
       e2.id_persona AS empleado_2, e2.puesto AS puesto_2,
       e1.id_sucursal
FROM empleado e1
JOIN empleado e2 ON e1.id_sucursal = e2.id_sucursal
                AND e1.id_persona < e2.id_persona
ORDER BY e1.id_persona;
