-- Consultas individuales de Martinez Vazquez Alejandra (Farmacia VitalMed). El contenedor las ejecuta.

\echo '--- Consulta 1 (correlacionada) ---'
\echo 'Pregunta: Que medicamentos tienen en una sucursal menos existencias que el promedio de esa misma sucursal?'
SELECT a.id_sucursal, m.nombre AS medicamento, a.cantidad
FROM almacena a
JOIN medicamento m ON m.id_medicamento = a.id_medicamento
WHERE a.cantidad < (SELECT AVG(a2.cantidad)
                    FROM almacena a2
                    WHERE a2.id_sucursal = a.id_sucursal)
ORDER BY a.id_sucursal, m.nombre;

\echo '--- Consulta 2 (reunion de tres tablas, calculo de tuplas) ---'
\echo 'Pregunta: Que pacientes han recibido alguna receta de un doctor de Pediatria?'
SELECT DISTINCT p.id_persona, p.nombre_pila, p.ap_paterno
FROM persona p
JOIN receta r ON r.id_paciente = p.id_persona
JOIN doctor d ON d.id_persona  = r.id_doctor
WHERE d.especialidad = 'Pediatria'
ORDER BY p.id_persona;

\echo '--- Consulta 3 (tabla derivada con agrupacion) ---'
\echo 'Pregunta: Que medicamentos se venden al publico a mas del 150% de su mejor precio de compra, y cual es su margen?'
SELECT m.id_medicamento,
       m.nombre,
       m.costo,
       c.mejor_compra,
       ROUND((m.costo - c.mejor_compra) / c.mejor_compra * 100, 1) AS margen_pct
FROM medicamento m
JOIN (SELECT id_medicamento, MIN(precio_compra) AS mejor_compra
      FROM suministra
      GROUP BY id_medicamento) c ON c.id_medicamento = m.id_medicamento
WHERE m.costo > 1.5 * c.mejor_compra
ORDER BY margen_pct DESC;
