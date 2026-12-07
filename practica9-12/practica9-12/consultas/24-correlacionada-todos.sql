-- 24. Subconsulta correlacionada (pregunta con «todos»)
-- Pregunta: ¿Qué proveedores suministran todos los medicamentos que almacena la sucursal Sur (id 3)?
-- Filas esperadas: 1

SELECT p.id_proveedor, p.nombre
FROM proveedor p
WHERE NOT EXISTS (
    SELECT 1
    FROM almacena a
    WHERE a.id_sucursal = 3
      AND NOT EXISTS (
          SELECT 1 FROM suministra s
          WHERE s.id_proveedor = p.id_proveedor
            AND s.id_medicamento = a.id_medicamento));
