-- 06. Funciones agregadas (COUNT y nulos)
-- Pregunta: ¿Cuántas personas hay registradas y cuántas de ellas tienen apellido materno?
-- Filas esperadas: 1

SELECT COUNT(*)           AS total_personas,
       COUNT(ap_materno) AS con_apellido_materno
FROM persona;
