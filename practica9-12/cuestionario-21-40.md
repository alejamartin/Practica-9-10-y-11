# Ejercicio 3.2 - Preguntas 21 a 40 de `universidad_avanzada`

Base: `universidad_avanzada` en PostgreSQL 16 (contenedor Docker), cargada con el DDL y el DML revisados para 2027-1.
Las sentencias están en [`cuestionario-21-40.sql`](cuestionario-21-40.sql), cada una con su número.
Los resultados de abajo son los que devolvió nuestra base al ejecutar ese archivo.

Cuando la pregunta pide "el más" o "la más", la consulta compara contra el máximo (`= (SELECT MAX ...)` o
`HAVING COUNT(*) = (SELECT MAX ...)`) y no usa `LIMIT 1`, así que devuelve a todos los empatados.
Para la pregunta 36 se usa `grupos.inscritos`, la cifra oficial de control escolar.

Cómo se comprobó cada resultado: se contó a mano con los datos del DML (columna "Comprobación").

| # | Pregunta | Resultado | Comprobación |
|---|----------|-----------|--------------|
| 21 | Profesores con su departamento | 15 filas (tabla abajo) | Hay 15 profesores en el DML y todos tienen departamento. Se usó `LEFT JOIN` para no perder a ninguno. |
| 22 | Estudiantes inscritos en asignaturas de Ciencias de la Computación | **7** | Los grupos 1 a 6 son de CS101, CS102, CS201 y CS202. Sus inscripciones tienen 7 matrículas distintas. |
| 23 | Asignaturas con sus prerequisitos | 19 filas (tabla abajo) | Coincide con las 19 filas de `prerequisitos`. |
| 24 | Profesores TIT que imparten grupos en 2024-1 | **6** | Los TIT con grupo son P001, P003, P005, P007, P010 y P012. |
| 25 | Estudiantes con tutor del departamento de Matemáticas | **2** | Solo P003 (Matemáticas) es tutor de alguien: 2023-004 y 2023-005. |
| 26 | Profesor(es) con el salario más alto | Patricia Hernández Cruz, 60000.00 | El máximo del DML es 60000 y solo lo tiene P007. |
| 27 | Profesores que ganan más que el promedio | **6** | Promedio = 694000/15 = 46266.67. Ganan más: 55000, 58000, 56000, 60000, 57000 y 59000. |
| 28 | Estudiante(s) con el promedio más alto | Carmen Flores Vega, 9.50 | El máximo de `promedio` es 9.50 y solo lo tiene 2022-001. |
| 29 | Asignaturas con más créditos totales que el promedio | **6** | Promedio = 132/21 = 6.29. Las 6 con 7 créditos: CS202, CS302, SE202, NET201, SEC301 y SEC401. |
| 30 | Departamento(s) con el mayor presupuesto | Inteligencia Artificial, 600000.00 | El máximo es 600000 y solo lo tiene ese departamento. |
| 31 | Departamento(s) con más profesores | Ciencias de la Computación, 3 | Tiene P001, P002 y P008. Los demás tienen 2. |
| 32 | Profesor(es) que imparten más grupos en 2024-1 | Ana García Martínez, 4 | P001 tiene CS101-A, CS102-A, CS102-B y CS202-A. El siguiente es P003 con 3. |
| 33 | Tutores con más de 2 estudiantes | Ana García Martínez, 3 | P001 es tutor de 2023-001, 2023-002 y 2021-003. Los demás tienen 2 o menos. |
| 34 | Promedio de calificaciones finales de aprobados | **8.88** | 14 aprobados con suma 124.38; 124.38 / 14 = 8.884, que redondea a 8.88. |
| 35 | Asignaturas por nivel | Avanzado 7, Básico 4, Especialización 2, Intermedio 8 | Suman 21, igual que las asignaturas del DML. |
| 36 | Grupos al límite o en sobrecupo | **2** (CS101-B 40/40 y MA101-B 46/45) | Solo esos dos grupos tienen `inscritos >= cupo`. |
| 37 | Asignaturas sin prerequisitos | **6** | CS101, MA101, SE201, SI201, NET201 y SEC201 no aparecen como `asignatura` en `prerequisitos`. |
| 38 | Profesores que no imparten grupos en 2024-1 | **1** | Solo P008 (Roberto Silva Moreno) no tiene grupo. |
| 39 | Estudiantes con promedio superior al promedio general | **8** | Promedio = 130.4/15 = 8.693. Lo superan 9.2, 8.9, 9.5, 8.7, 9.1, 9.3, 8.8 y 9.4. |
| 40a | Asignatura más popular contando filas de `inscripciones` | Estructuras de Datos (CS102), 3 | Grupo 3 tiene 2 inscripciones y grupo 4 tiene 1. Las demás asignaturas tienen 2 o menos. |
| 40b | Asignatura más popular con la cifra oficial `grupos.inscritos` | Cálculo I (MA101), 86 | 40 + 46 = 86. |

La pregunta 40 da respuestas distintas según la fuente: `inscripciones` solo tiene a los 15 alumnos de ejemplo y
`grupos.inscritos` cuenta a todos los del grupo. Por eso se entregan las dos versiones.

## Detalle de las consultas que devuelven tablas

### 21. Profesores con su departamento

| profesor | departamento |
|----------|--------------|
| Fernando Castro Mora | Seguridad Informática |
| Diego Flores Núñez | Matemáticas |
| Ana García Martínez | Ciencias de la Computación |
| Laura Gómez Torres | Ingeniería de Software |
| Patricia Hernández Cruz | Inteligencia Artificial |
| Elena Jiménez Ortiz | Redes y Telecomunicaciones |
| María López Fernández | Matemáticas |
| Jorge Martín Díaz | Sistemas de Información |
| Sofía Mendoza Cruz | Sistemas de Información |
| Luis Pérez Rodríguez | Ciencias de la Computación |
| Isabel Ramos Vargas | Seguridad Informática |
| Carlos Ruiz Sánchez | Ingeniería de Software |
| Roberto Silva Moreno | Ciencias de la Computación |
| Miguel Torres Castillo | Redes y Telecomunicaciones |
| Carmen Vega Ramírez | Inteligencia Artificial |

(15 filas)

### 23. Asignaturas con sus prerequisitos

| asignatura | prerequisito |
|------------|--------------|
| Álgebra Lineal | Cálculo II |
| Algoritmos Avanzados | Estructuras de Datos |
| Aprendizaje Automático | Inteligencia Artificial |
| Aprendizaje Automático | Matemáticas Discretas |
| Arquitectura de Software | Ingeniería de Software II |
| Bases de Datos | Estructuras de Datos |
| Business Intelligence | Bases de Datos |
| Business Intelligence | Sistemas de Información |
| Cálculo II | Cálculo I |
| Criptografía | Fundamentos de Seguridad |
| Criptografía | Matemáticas Discretas |
| Deep Learning | Aprendizaje Automático |
| Estructuras de Datos | Introducción a la Programación |
| Ethical Hacking | Criptografía |
| Ingeniería de Software II | Ingeniería de Software I |
| Inteligencia Artificial | Álgebra Lineal |
| Inteligencia Artificial | Algoritmos Avanzados |
| Matemáticas Discretas | Álgebra Lineal |
| Redes Avanzadas | Redes de Computadoras |

(19 filas)

### 36 (detalle). Grupos al límite o en sobrecupo

| id_grupo | codigo_asignatura | inscritos | cupo |
|----------|-------------------|-----------|------|
| 2 | CS101 | 40 | 40 |
| 11 | MA101 | 46 | 45 |
