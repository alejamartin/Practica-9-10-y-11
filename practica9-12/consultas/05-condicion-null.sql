-- 05. Condiciones (manejo de NULL)
-- Pregunta: ¿Qué personas no tienen apellido materno registrado?
-- Filas esperadas: 1

SELECT id_persona, nombre_pila, ap_paterno
FROM persona
WHERE ap_materno IS NULL;
