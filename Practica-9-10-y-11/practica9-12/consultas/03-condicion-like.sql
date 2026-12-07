-- 03. Condiciones (LIKE)
-- Pregunta: ¿Qué medicamentos tienen «cilina» en su nombre (antibióticos tipo penicilina)?
-- Filas esperadas: 1

SELECT id_medicamento, nombre
FROM medicamento
WHERE nombre LIKE '%cilina%';
