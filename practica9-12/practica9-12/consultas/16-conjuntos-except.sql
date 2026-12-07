-- 16. Operaciones de conjuntos (EXCEPT)
-- Pregunta: ¿Qué medicamentos no tienen ninguna orden de reposición?
-- Filas esperadas: 2

SELECT id_medicamento FROM medicamento
EXCEPT
SELECT id_medicamento FROM orden_reposicion
ORDER BY id_medicamento;
