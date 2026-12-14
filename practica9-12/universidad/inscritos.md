# Ejercicio 4.1 - `grupos.inscritos` al día con disparadores

Gestor: PostgreSQL 16 (contenedor Docker). Se trabaja en una **copia** de la base: `universidad_copia`, creada con
`CREATE DATABASE universidad_copia TEMPLATE universidad_avanzada`. La base original no se toca.

Archivos en esta carpeta:
- `01_ddl_postgres.sql` y `02_dml.sql`: crean `universidad_avanzada` (DDL convertido a PostgreSQL y DML revisado 2027-1).
- `03_inscritos_disparadores.sql`: recalcula la columna y crea el disparador.
- `04_inscritos_pruebas.sql`: las pruebas. Terminan con error si alguna falla.

## Cómo se ejecuta

```bash
psql -U postgres -d postgres -c "DROP DATABASE IF EXISTS universidad_copia" -c "CREATE DATABASE universidad_copia TEMPLATE universidad_avanzada"
psql -U postgres -d universidad_copia -v ON_ERROR_STOP=1 -f 03_inscritos_disparadores.sql
psql -U postgres -d universidad_copia -v ON_ERROR_STOP=1 -f 04_inscritos_pruebas.sql
```

## 1. Punto de partida

En la base original `grupos.inscritos` es la cifra oficial de control escolar, y no coincide con las filas de
`inscripciones` (ej. CS101-A dice 35 y tiene 2 filas). En la copia se recalcula con el conteo real:

```sql
UPDATE grupos g
SET inscritos = (SELECT COUNT(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);
```

La consulta de control es la vista `v_grupos_descuadrados`. Si devuelve 0 filas, ningún grupo está descuadrado.

## 2. El disparador

| Elemento | Decisión |
|----------|----------|
| Regla del dominio | `grupos.inscritos` debe ser igual al número de filas de `inscripciones` de ese grupo. |
| Evento | `AFTER INSERT OR DELETE OR UPDATE OF id_grupo` sobre `inscripciones`. |
| Nivel | Por fila (`FOR EACH ROW`): suma o resta 1 solo en los grupos afectados. |
| Alta | suma 1 al grupo nuevo. |
| Baja | resta 1 al grupo viejo. |
| Cambio de grupo | resta 1 al grupo viejo y suma 1 al nuevo. Si el `id_grupo` no cambia, no hace nada. |

**Por qué un disparador y no una restricción.** `inscritos` depende de otra tabla. Un `CHECK` solo ve la fila que se
escribe y no puede contar filas de `inscripciones`. `UNIQUE` y la clave foránea tampoco calculan conteos. Otra opción
sería no guardar la columna y calcularla con `COUNT(*)`, pero `inscritos` es la cifra que usa control escolar.

**Carga masiva.** Con cien mil altas el disparador hace cien mil `UPDATE` sobre `grupos`, y cada uno crea una versión
nueva de la fila. Para cargas grandes convendría un disparador por sentencia con tablas de transición
(`REFERENCING NEW TABLE`), que hace un solo `UPDATE` agrupado por grupo.

**Limitación.** El disparador no cubre renumerar `grupos.id_grupo` (cambiar la llave primaria). Es una operación que
en este sistema no se hace.

## 3. Pruebas

| Prueba | Qué hace | Resultado esperado |
|--------|----------|--------------------|
| alta | inscribe a 2024-002 en el grupo 3 | grupo 3: 2 → 3, sin descuadres |
| baja | borra la inscripción de 2023-003 en el grupo 4 | grupo 4: 1 → 0, sin descuadres |
| cambio de grupo | 2024-001 pasa del grupo 1 al grupo 2 | grupo 1: 2 → 1 y grupo 2: 0 → 1, sin descuadres |
| donde no actúa | cambia una calificación y reasigna el mismo `id_grupo` | `inscritos` no cambia |
| experimento d | borra al estudiante 2022-001 | grupos 7, 8 y 17 quedan en 1, 1 y 0, sin descuadres |
| experimento d sin disparador | lo mismo con el disparador desactivado | quedan 3 grupos descuadrados |

Cada prueba corre en un bloque que termina deshaciendo sus cambios, así que la base queda igual.

### Experimento d en PostgreSQL

El estudiante 2022-001 tiene una tutoría con `ON DELETE RESTRICT`, por eso la prueba la borra primero. Después el
`DELETE` del estudiante arrastra sus 3 inscripciones por `ON DELETE CASCADE` (grupos 7, 8 y 17).

En PostgreSQL los borrados en cascada **sí activan** los disparadores de la tabla hija: la prueba con el disparador
deja todo cuadrado y la prueba sin él deja 3 grupos descuadrados. No hace falta ninguna solución adicional. En MySQL o
MariaDB las cascadas no activan disparadores, y habría que resolverlo de otra forma.

## Resultado de la ejecución

Salida de `04_inscritos_pruebas.sql` en nuestra base (PostgreSQL 16 en Docker):

```
NOTICE:  OK 4.1-alta: grupo 3 paso de 2 a 3 y no hay grupos descuadrados
NOTICE:  OK 4.1-baja: grupo 4 paso de 1 a 0 y no hay grupos descuadrados
NOTICE:  OK 4.1-cambio: grupo 1 paso de 2 a 1, grupo 2 de 0 a 1, sin grupos descuadrados
NOTICE:  OK 4.1-no-actua: calificacion y mismo grupo no cambian inscritos (sigue en 2)
NOTICE:  OK 4.1-experimento-d: borrar al estudiante 2022-001 dejo los grupos 7, 8 y 17 en 1, 1 y 0, sin descuadres
NOTICE:  OK 4.1-sin-disparador: sin el disparador quedan 3 grupos descuadrados (7, 8 y 17)

=== Despues de todas las pruebas la base quedo igual: grupos descuadrados ===
 grupos_descuadrados
---------------------
                   0

   tgname    | tgenabled
-------------+-----------
 trg_inscritos | O

=============== TODO CORRECTO 4.1 ===============
```

Con el disparador, el experimento d deja los 3 grupos cuadrados. Sin él, quedan 3 descuadrados. Esto confirma que
en PostgreSQL el borrado en cascada sí activa el disparador.
