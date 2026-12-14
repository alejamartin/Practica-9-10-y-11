-- 04. Condiciones (BETWEEN e IN)
-- Pregunta: ¿Qué medicamentos de las marcas Advil, Cozaar o Tempra caducan en el primer semestre de 2027?
-- Filas esperadas: 2

SELECT id_medicamento, nombre, marca, caducidad
FROM medicamento
WHERE marca IN ('Advil', 'Cozaar', 'Tempra')
  AND caducidad BETWEEN '2027-01-01' AND '2027-06-30'
ORDER BY caducidad;
