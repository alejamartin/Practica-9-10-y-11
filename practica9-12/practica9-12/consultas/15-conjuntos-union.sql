-- 15. Operaciones de conjuntos (UNION)
-- Pregunta: ¿Qué números de teléfono hay registrados, tanto de personas como de proveedores?
-- Filas esperadas: 12

SELECT telefono FROM persona
UNION
SELECT telefono FROM telefono_proveedor
ORDER BY telefono;
