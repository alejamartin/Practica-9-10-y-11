-- 23. Subconsulta correlacionada (NOT EXISTS)
-- Pregunta: ¿Qué proveedores no tienen ninguna orden de reposición?
-- Filas esperadas: 1

SELECT p.id_proveedor, p.nombre
FROM proveedor p
WHERE NOT EXISTS (
    SELECT 1 FROM orden_reposicion o
    WHERE o.id_proveedor = p.id_proveedor);
