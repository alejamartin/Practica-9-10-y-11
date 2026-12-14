# Ejercicio 4.4 - Permisos sobre procedimientos (Farmacia VitalMed)

Migraciones: `006_roles_practica4.sql` (estado de la Practica 4) y `007_permisos_procedimientos.sql`
(el cambio de este ejercicio). Pruebas: `pruebas/p1-rol-sin-escritura-directa.sql` y
`pruebas/p2-rol-ejecuta-procedimiento.sql`.

> Los nombres de rol (`rol_consulta`, `rol_aplicacion`) son los usados por el equipo en este repositorio.
> Si la matriz de la Practica 4 usa otros nombres, hay que unificarlos en las migraciones 006 y 007.
> Los resultados de abajo son los que debe devolver la base; compare con la salida de la corrida.

## Antes y despues

El rol de la aplicacion escribia directo en cinco tablas. Ahora solo puede **llamar** a los procedimientos que
las modifican.

```sql
-- 006 (Practica 4): escritura directa
GRANT INSERT, UPDATE, DELETE ON venta, detalle_venta, receta, almacena, orden_reposicion TO rol_aplicacion;

-- 007 (este ejercicio): se retira y se da EXECUTE en su lugar
REVOKE INSERT, UPDATE, DELETE ON venta, detalle_venta, receta, almacena, orden_reposicion FROM rol_aplicacion;

REVOKE EXECUTE ON PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_recibir_orden(INT) FROM PUBLIC;
GRANT  EXECUTE ON PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT) TO rol_aplicacion;
GRANT  EXECUTE ON PROCEDURE sp_recibir_orden(INT) TO rol_aplicacion;

ALTER PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT)
    SECURITY DEFINER SET search_path = public, pg_temp;
ALTER PROCEDURE sp_recibir_orden(INT)
    SECURITY DEFINER SET search_path = public, pg_temp;
```

**Por que `SECURITY DEFINER`.** Sin el, el procedimiento se ejecuta con los permisos de quien lo llama:
`rol_aplicacion` podria llamarlo, pero el `INSERT` interno fallaria porque ya no tiene permiso. Con `SECURITY DEFINER`
se ejecuta con los permisos del dueno (el usuario que creo la base). Las tres precauciones que lo hacen seguro:

1. `SET search_path = public, pg_temp`: nadie puede desviar los nombres de tabla con un esquema propio.
2. `REVOKE EXECUTE ... FROM PUBLIC`: PostgreSQL da `EXECUTE` a todos por omision; se retira y se otorga solo a quien debe.
3. Los procedimientos validan sus parametros (empleado, medicamento, existencias, receta) antes de escribir.

## Matriz de permisos actualizada

`S` = SELECT, `I` = INSERT, `U` = UPDATE, `D` = DELETE, `X` = EXECUTE, `-` = sin permiso.

| Objeto | rol_consulta | rol_aplicacion (Practica 4) | rol_aplicacion (ahora) |
|---|---|---|---|
| venta, detalle_venta, receta, almacena, orden_reposicion | - | S I U D | **S** |
| medicamento, sucursal, proveedor | - | S | S |
| empleado, persona, paciente, doctor | - | - | - |
| v_reporte_ventas, v_empleado_publico, v_medicamento_libre, v_venta_total | S | - | - |
| sp_registrar_venta, sp_recibir_orden | - | X (por PUBLIC) | **X (explicito)**; PUBLIC ya no |

## Demostracion

`p1-rol-sin-escritura-directa.sql` (con `SET LOCAL ROLE rol_aplicacion`). Esperado:

| Intento | Resultado esperado |
|---|---|
| `SELECT COUNT(*) FROM venta` | permitido: 4 renglones |
| `INSERT INTO venta ...` | `permission denied for table venta` |
| `UPDATE almacena ...` | `permission denied for table almacena` |
| `DELETE FROM detalle_venta ...` | `permission denied for table detalle_venta` |
| `UPDATE orden_reposicion ...` | `permission denied for table orden_reposicion` |
| `INSERT INTO receta ...` | `permission denied for table receta` |

`p2-rol-ejecuta-procedimiento.sql`. Esperado:

```
ANTES:   ventas=4 stock(1,101)=45 stock(2,101)=12
DESPUES: ventas=5 stock(1,101)=43 stock(2,101)=62 orden702=Recibida
```

El mismo `rol_aplicacion` que no puede hacer `INSERT INTO venta` si puede hacer
`CALL sp_registrar_venta(6, 101, 2, NULL, NULL, NULL, v_id)` y `CALL sp_recibir_orden(702)`: la venta se
registra y baja el stock de 45 a 43 por el disparador; la orden 702 queda `Recibida` y la sucursal 2 pasa de 12 a 62 piezas.
`rol_consulta` intenta `CALL sp_recibir_orden(703)` y recibe `permission denied for procedure sp_recibir_orden`.
Las pruebas terminan con `OK 4.4-A` y `OK 4.4-B` y deshacen todo.
