-- ============================================================================
-- CUESTIONARIO PRACTICA 5.1 - PREGUNTAS 21 A 40 (base universidad_avanzada, version 2027-1)
-- Ejercicio 3.2. Cada sentencia lleva su numero. Donde la pregunta pide "el mas" o "la mas",
-- la consulta compara contra el MAXIMO (no usa LIMIT 1), asi que devuelve a todos los empatados.
-- La pregunta 36 usa grupos.inscritos (la cifra oficial de control escolar).
-- Ejecutar:  psql -U <usuario> -d universidad_avanzada -f cuestionario-21-40.sql
-- ============================================================================

\echo '=== 21. Profesores con su departamento ==='
SELECT p.nombre || ' ' || p.apellido AS profesor, d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d ON d.id_departamento = p.id_departamento
ORDER BY p.apellido, p.nombre;

\echo '=== 22. Estudiantes inscritos en asignaturas de Ciencias de la Computacion ==='
SELECT COUNT(DISTINCT i.matricula_estudiante) AS estudiantes
FROM inscripciones i
JOIN grupos g        ON g.id_grupo = i.id_grupo
JOIN asignaturas a   ON a.codigo = g.codigo_asignatura
JOIN departamentos d ON d.id_departamento = a.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';

\echo '=== 23. Asignaturas con sus prerequisitos ==='
SELECT a.nombre AS asignatura, p.nombre AS prerequisito
FROM prerequisitos r
JOIN asignaturas a ON a.codigo = r.asignatura
JOIN asignaturas p ON p.codigo = r.prerequisito
ORDER BY a.nombre, p.nombre;

\echo '=== 24. Profesores TIT que imparten grupos en 2024-1 ==='
SELECT COUNT(DISTINCT p.dni) AS profesores
FROM profesores p
JOIN grupos g ON g.dni_profesor = p.dni
WHERE p.categoria = 'TIT'
  AND g.semestre = '2024-1';

\echo '=== 25. Estudiantes con tutor del departamento de Matematicas ==='
SELECT COUNT(*) AS estudiantes
FROM estudiantes e
JOIN profesores p    ON p.dni = e.tutor_dni
JOIN departamentos d ON d.id_departamento = p.id_departamento
WHERE d.nombre = 'Matemáticas';

\echo '=== 26. Profesor(es) con el salario mas alto (sigue funcionando con empates) ==='
SELECT nombre || ' ' || apellido AS profesor, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores)
ORDER BY apellido, nombre;

\echo '=== 27. Profesores que ganan mas que el salario promedio ==='
SELECT COUNT(*) AS profesores
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);

\echo '=== 28. Estudiante(s) con el promedio mas alto (sigue funcionando con empates) ==='
SELECT nombre || ' ' || apellido AS estudiante, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes)
ORDER BY apellido, nombre;

\echo '=== 29. Asignaturas con mas creditos totales que el promedio ==='
SELECT COUNT(*) AS asignaturas
FROM asignaturas
WHERE creditos_teoria + creditos_practica >
      (SELECT AVG(creditos_teoria + creditos_practica) FROM asignaturas);

\echo '=== 30. Departamento(s) con el mayor presupuesto (sigue funcionando con empates) ==='
SELECT nombre, presupuesto
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos)
ORDER BY nombre;

\echo '=== 31. Departamento(s) con mas profesores (sigue funcionando con empates) ==='
SELECT d.nombre, COUNT(*) AS profesores
FROM departamentos d
JOIN profesores p ON p.id_departamento = d.id_departamento
GROUP BY d.id_departamento, d.nombre
HAVING COUNT(*) = (SELECT MAX(c)
                   FROM (SELECT COUNT(*) AS c
                         FROM profesores
                         WHERE id_departamento IS NOT NULL
                         GROUP BY id_departamento) t)
ORDER BY d.nombre;

\echo '=== 32. Profesor(es) que imparten mas grupos en 2024-1 (sigue funcionando con empates) ==='
SELECT p.nombre || ' ' || p.apellido AS profesor, COUNT(*) AS grupos
FROM grupos g
JOIN profesores p ON p.dni = g.dni_profesor
WHERE g.semestre = '2024-1'
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(*) = (SELECT MAX(c)
                   FROM (SELECT COUNT(*) AS c
                         FROM grupos
                         WHERE semestre = '2024-1' AND dni_profesor IS NOT NULL
                         GROUP BY dni_profesor) t)
ORDER BY profesor;

\echo '=== 33. Tutores con mas de 2 estudiantes ==='
SELECT p.nombre || ' ' || p.apellido AS tutor, COUNT(*) AS estudiantes
FROM estudiantes e
JOIN profesores p ON p.dni = e.tutor_dni
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(*) > 2
ORDER BY tutor;

\echo '=== 34. Promedio de calificaciones finales de aprobados ==='
SELECT ROUND(AVG(calificacion_final), 2) AS promedio_aprobados
FROM inscripciones
WHERE estado = 'Aprobado';

\echo '=== 35. Asignaturas por nivel ==='
SELECT nivel, COUNT(*) AS asignaturas
FROM asignaturas
GROUP BY nivel
ORDER BY nivel;

\echo '=== 36. Grupos al limite o en sobrecupo (usa grupos.inscritos, la cifra oficial) ==='
SELECT COUNT(*) AS grupos_al_limite
FROM grupos
WHERE inscritos >= cupo;

\echo '=== 36 (detalle). Cuales son ==='
SELECT id_grupo, codigo_asignatura, inscritos, cupo
FROM grupos
WHERE inscritos >= cupo
ORDER BY id_grupo;

\echo '=== 37. Asignaturas sin prerequisitos ==='
SELECT COUNT(*) AS asignaturas
FROM asignaturas a
WHERE NOT EXISTS (SELECT 1 FROM prerequisitos r WHERE r.asignatura = a.codigo);

\echo '=== 38. Profesores que no imparten grupos en 2024-1 ==='
SELECT COUNT(*) AS profesores
FROM profesores p
WHERE NOT EXISTS (SELECT 1 FROM grupos g
                  WHERE g.dni_profesor = p.dni AND g.semestre = '2024-1');

\echo '=== 39. Estudiantes con promedio superior al promedio general ==='
SELECT COUNT(*) AS estudiantes
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);

\echo '=== 40a. Asignatura(s) mas popular(es) en 2024-1, contando renglones de inscripciones ==='
SELECT a.codigo, a.nombre, COUNT(*) AS inscripciones
FROM inscripciones i
JOIN grupos g      ON g.id_grupo = i.id_grupo
JOIN asignaturas a ON a.codigo = g.codigo_asignatura
WHERE g.semestre = '2024-1'
GROUP BY a.codigo, a.nombre
HAVING COUNT(*) = (SELECT MAX(c)
                   FROM (SELECT COUNT(*) AS c
                         FROM inscripciones i2
                         JOIN grupos g2 ON g2.id_grupo = i2.id_grupo
                         WHERE g2.semestre = '2024-1'
                         GROUP BY g2.codigo_asignatura) t)
ORDER BY a.codigo;

\echo '=== 40b. Asignatura(s) mas popular(es) en 2024-1, con la cifra oficial grupos.inscritos ==='
SELECT a.codigo, a.nombre, SUM(g.inscritos) AS inscritos
FROM grupos g
JOIN asignaturas a ON a.codigo = g.codigo_asignatura
WHERE g.semestre = '2024-1'
GROUP BY a.codigo, a.nombre
HAVING SUM(g.inscritos) = (SELECT MAX(s)
                           FROM (SELECT SUM(inscritos) AS s
                                 FROM grupos
                                 WHERE semestre = '2024-1'
                                 GROUP BY codigo_asignatura) t)
ORDER BY a.codigo;
