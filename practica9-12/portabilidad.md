# Ejercicio 2.3 - Nuestro esquema en un segundo gestor (SQLite)

Gestor principal: PostgreSQL 16. Segundo gestor: **SQLite** (módulo `sqlite3` de Python, dentro de un contenedor
`python:3-alpine`). Se cargó el esquema de la migración 001 y los datos iniciales de VitalMed, y se ejecutaron
**cinco consultas del equipo**: 03, 12, 15, 22 y 25.

Archivos (en [`portabilidad/`](portabilidad/)):
- `sqlite_01_esquema.sql` y `sqlite_02_datos.sql`: esquema portado y datos.
- `sqlite_03_consultas.sql`: las cinco consultas adaptadas.
- `sqlite_04_sin_adaptar.sql`: lo que pasa sin adaptar.
- `run_sqlite.py`: lo ejecuta todo y muestra los resultados.

```bash
cd practica9-12/portabilidad
docker run --rm -v "$PWD:/work" -w /work python:3-alpine python run_sqlite.py
```

## 1. Cambios que hubo que hacer

| # | Dónde | Cambio | ¿Estándar o extensión? | ¿Dio error? |
|---|-------|--------|------------------------|-------------|
| 1 | Esquema, 16 `DROP TABLE` | Quitar `CASCADE` de `DROP TABLE IF EXISTS x CASCADE` | `CASCADE`/`RESTRICT` en `DROP` es parte del estándar, pero SQLite no lo implementa | Sí: `near "CASCADE": syntax error` |
| 2 | Esquema | Agregar `PRAGMA foreign_keys = ON` al inicio | `PRAGMA` es una extensión de SQLite. Las claves foráneas sí son estándar | **No da error** si se omite, ver sección 3 |
| 3 | Consulta 25 | Cambiar `v.fecha::date` por `date(v.fecha)` | `::` es una extensión de PostgreSQL y `date()` es una función propia de SQLite. La forma estándar es `CAST(x AS DATE)` | Sí con `::`: `unrecognized token: ":"` |

Todo lo demás se ejecutó **sin cambios**: los tipos (`INT`, `VARCHAR(n)`, `NUMERIC(10,2)`, `DATE`, `TIMESTAMP`),
`CHECK`, `UNIQUE`, claves foráneas con `ON DELETE` y `ON UPDATE`, `CREATE VIEW`, `LEFT JOIN`, `UNION`,
`EXISTS`, `WITH` y funciones de ventana (`SUM() OVER`).

## 2. Las cinco consultas

| Consulta | ¿Cambió la sentencia? | Resultado en SQLite | ¿Coincide con PostgreSQL? |
|----------|----------------------|---------------------|---------------------------|
| 03 `LIKE '%cilina%'` | No | 1 fila: 102, Amoxicilina 500mg | Sí |
| 12 reunión externa (ventas por sucursal) | No | Centro 3, Norte 1, Sur 0 (3 filas) | Sí |
| 15 `UNION` de teléfonos | No | 12 filas (8 de personas y 4 de proveedores) | Sí |
| 22 `EXISTS` correlacionada | No | 6 Farmaceutico, 8 Encargado (2 filas) | Sí |
| 25 `WITH` y ventana | Sí (cambio 3) | 2026-11-10: 432 / 432, 2026-11-11: 330 / 762, 2026-11-12: 230 / 992 | Sí en valor. En SQLite se ve `432` y no `432.00` |

La diferencia de presentación de la consulta 25 viene de cómo SQLite maneja los tipos: `NUMERIC(10,2)` solo le
indica una afinidad y no fuerza dos decimales, así que un `432.00` se muestra como `432`. El valor es el mismo.

## 3. Lo que no da error

El PDF advierte que lo peligroso es lo que no falla. Esto es lo que salió en SQLite:

1. **`CAST(v.fecha AS DATE)` no da error y devuelve otro resultado.** La consulta 25 con esa forma estándar
   devuelve **una sola fila**: `2026 | 992 | 992`. SQLite no tiene un tipo `DATE` real: `CAST(... AS DATE)` le da
   afinidad numérica y se queda con el `2026` del inicio del texto. Se pierde la agrupación por día.
2. **`LIKE` no distingue mayúsculas en SQLite.** El patrón `'%CILINA%'` encuentra la Amoxicilina. En PostgreSQL
   devolvería 0 filas. La consulta 03 original, en minúsculas, da lo mismo en los dos gestores, pero la misma
   consulta con otra capitalización no.
3. **Las claves foráneas vienen apagadas.** Sin `PRAGMA foreign_keys = ON`, SQLite aceptó insertar una venta de un
   empleado inexistente (id 99) sin avisar y dejó una venta huérfana. Con el `PRAGMA`, la misma inserción dio
   `FOREIGN KEY constraint failed`. En PostgreSQL las claves foráneas siempre se cumplen.
4. **`||` en MySQL y MariaDB.** El PDF advierte que ahí `||` devuelve 0 en lugar de concatenar. No lo probamos
   porque usamos SQLite, donde `||` sí concatena como en el estándar.

## 4. Qué habría que reescribir de la Parte 4 (disparadores, procedimientos y permisos)

Sin haberlo probado en SQLite, según su documentación:
- **Procedimientos almacenados** (`sp_registrar_venta`, `sp_recibir_orden`): SQLite no tiene `CREATE PROCEDURE`.
  La lógica tendría que pasar a la aplicación, dentro de una transacción.
- **Disparadores:** SQLite no usa funciones PL/pgSQL. El cuerpo va directo en `CREATE TRIGGER ... BEGIN ... END`
  y los errores se levantan con `RAISE(ABORT, 'mensaje')`, no con `RAISE EXCEPTION`.
- **Permisos** (`GRANT`, roles, `SECURITY DEFINER`): SQLite no tiene roles ni permisos por objeto, así que todo el
  ejercicio 4.4 no tendría equivalente.
