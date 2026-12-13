# Ejercicio 2.2 - Vistas (Farmacia VitalMed)

Las tres vistas se crean en `migraciones/003_vistas.sql`. Los permisos de los roles estan en
`migraciones/006_roles_practica4.sql`. Cada vista tiene una prueba en `pruebas/` que ejecuta el
contenedor (`v1-...`, `v2-...`, `v3-...`).

> Los resultados de abajo son los que debe devolver la base; compare con la salida de
> `docker compose up --exit-code-from runner` (lineas `NOTICE`) antes de entregar.

## 1. Vista de reporte: `v_reporte_ventas`

Oculta una reunion de **seis tablas** (`venta`, `detalle_venta`, `medicamento`, `empleado`,
`persona`, `sucursal`). Quien la consulta no necesita conocer las llaves ni los `JOIN`.

```sql
CREATE VIEW v_reporte_ventas AS
SELECT v.id_venta,
       v.fecha,
       s.nombre                                                   AS sucursal,
       CONCAT_WS(' ', p.nombre_pila, p.ap_paterno, p.ap_materno)  AS empleado,
       m.nombre                                                   AS medicamento,
       dv.cantidad,
       dv.precio_unitario,
       dv.cantidad * dv.precio_unitario                           AS importe
FROM venta v
JOIN detalle_venta dv ON dv.id_venta       = v.id_venta
JOIN medicamento   m  ON m.id_medicamento  = dv.id_medicamento
JOIN empleado      e  ON e.id_persona      = v.id_empleado
JOIN persona       p  ON p.id_persona      = e.id_persona
JOIN sucursal      s  ON s.id_sucursal     = e.id_sucursal;
```

Uso:

```sql
SELECT id_venta, sucursal, empleado, medicamento, cantidad, importe
FROM v_reporte_ventas
ORDER BY id_venta, medicamento
LIMIT 4;
```

Resultado esperado (4 renglones):

| id_venta | sucursal | empleado | medicamento | cantidad | importe |
|---|---|---|---|---|---|
| 501 | VitalMed Centro | Sofia Herrera Nunez | Ibuprofeno 400mg | 1 | 92.00 |
| 501 | VitalMed Centro | Sofia Herrera Nunez | Paracetamol 500mg | 2 | 130.00 |
| 502 | VitalMed Centro | Sofia Herrera Nunez | Amoxicilina 500mg | 1 | 145.00 |
| 502 | VitalMed Centro | Sofia Herrera Nunez | Paracetamol 500mg | 1 | 65.00 |

Prueba `v1-vista-reporte.sql`: la vista tiene 6 renglones y un importe total de 992.00, y eso coincide
con la misma reunion escrita a mano. Salida esperada:
`OK 2.2-1: la vista v_reporte_ventas coincide con la reunion de 6 tablas`.

## 2. Vista de seguridad: `v_empleado_publico`

La tabla `empleado` guarda la `contrasena`, y `persona` el telefono. La vista expone solo lo que
cualquier consulta necesita.

```sql
CREATE VIEW v_empleado_publico AS
SELECT e.id_persona, p.nombre_pila, p.ap_paterno,
       e.id_sucursal, e.puesto, e.fecha_contratacion
FROM empleado e
JOIN persona  p ON p.id_persona = e.id_persona;
```

Permisos (migracion 006): `rol_consulta` solo recibe `SELECT` sobre vistas; sobre las tablas no recibe nada.

```sql
GRANT SELECT ON v_reporte_ventas, v_empleado_publico, v_medicamento_libre, v_venta_total TO rol_consulta;
```

Demostracion (`pruebas/v2-vista-seguridad.sql`, ejecutada con `SET LOCAL ROLE rol_consulta`):

| Intento | Resultado esperado |
|---|---|
| `SELECT COUNT(*) FROM v_empleado_publico` | permitido: 3 renglones |
| `SELECT contrasena FROM empleado` | `permission denied for table empleado` |
| `SELECT contrasena FROM v_empleado_publico` | `column "contrasena" does not exist` |

Funciona porque una vista se ejecuta con los permisos de su **dueno** (no del que la consulta):
`rol_consulta` puede leer lo que la vista muestra y nada mas.

## 3. Vista que intenta admitir UPDATE: `v_medicamento_libre`

```sql
CREATE VIEW v_medicamento_libre AS
SELECT id_medicamento, nombre, marca, tipo_venta, costo
FROM medicamento
WHERE tipo_venta = 'Libre'
WITH CHECK OPTION;
```

**PostgreSQL la acepta como actualizable.** Se puede comprobar:

```sql
SELECT table_name, is_updatable
FROM information_schema.views
WHERE table_name IN ('v_medicamento_libre', 'v_venta_total');
```

| table_name | is_updatable |
|---|---|
| v_medicamento_libre | YES |
| v_venta_total | NO |

**Por que si:** es una vista simple. Lee de **una sola tabla**, no usa `GROUP BY`, `DISTINCT`,
funciones de agregacion, `LIMIT` ni operaciones de conjuntos, y cada columna es una columna de la tabla
(no una expresion). El gestor puede traducir cada `UPDATE` sobre la vista a un `UPDATE` sobre `medicamento`.

**Por que `v_venta_total` no:** agrupa y suma (`GROUP BY`, `SUM`): un renglon de la vista resume varios
renglones de `detalle_venta`, y el gestor no puede saber a cual aplicar el cambio. Un `UPDATE` produce
`cannot update view "v_venta_total"`. Tampoco son actualizables las vistas con `JOIN`s como `v_reporte_ventas`.

Efectos de `WITH CHECK OPTION` (`pruebas/v3-vista-actualizable.sql`):

| Instruccion | Resultado esperado |
|---|---|
| `UPDATE v_medicamento_libre SET costo = costo + 5 WHERE id_medicamento = 101` | 1 renglon; el costo de la tabla `medicamento` pasa de 65.00 a 70.00 |
| mismo `UPDATE` sobre el medicamento 102 (de receta) | 0 renglones: la vista no lo ve |
| `UPDATE v_medicamento_libre SET tipo_venta = 'Receta' WHERE id_medicamento = 101` | `new row violates check option for view "v_medicamento_libre"` |
| `UPDATE v_venta_total SET total = 0 WHERE id_venta = 501` | `cannot update view "v_venta_total"` |

La prueba termina con `OK 2.2-3: v_medicamento_libre es actualizable y v_venta_total no` y deshace todo.
