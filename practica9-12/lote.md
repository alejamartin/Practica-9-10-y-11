# Ejercicio 2.4 - Edicion de valores en lote (Farmacia VitalMed)

## Situacion del dominio

La tabla `orden_reposicion` crece con ordenes ya cerradas que estorban en las consultas de inventario.
La farmacia quiere, en **una sola transaccion**:

1. Cancelar las ordenes `Pendiente` abandonadas hace mas de 90 dias.
2. Pasar a una tabla historica las ordenes cerradas (`Recibida` o `Cancelada`) de hace mas de 30 dias.
3. Quitarlas de `orden_reposicion`.

La tabla historica se crea en `migraciones/008_historial_ordenes.sql` (`orden_reposicion_historial`).
El lote esta en `pruebas/l1-lote-archivar-ordenes.sql`, con fecha de corte fija **2026-12-01** para que el resultado
no dependa del dia en que se ejecute. Termina con `ROLLBACK` para no alterar la base; cambiando
`ROLLBACK` por `COMMIT` se aplica de verdad.

## Las tres operaciones

```sql
BEGIN;

-- 1. UPDATE
UPDATE orden_reposicion
SET estado = 'Cancelada'
WHERE estado = 'Pendiente'
  AND fecha < DATE '2026-12-01' - 90;

-- 2. INSERT desde una consulta
INSERT INTO orden_reposicion_historial
       (id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado, fecha_archivo)
SELECT id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado, DATE '2026-12-01'
FROM orden_reposicion
WHERE estado IN ('Recibida', 'Cancelada')
  AND fecha < DATE '2026-12-01' - 30;

-- 3. DELETE con subconsulta
DELETE FROM orden_reposicion
WHERE id_orden IN (SELECT id_orden FROM orden_reposicion_historial);

COMMIT;
```

El orden importa: se cancela primero para que las pendientes abandonadas tambien se archiven, se copia antes de
borrar, y el `DELETE` usa el propio historial como lista de lo que ya esta a salvo.

## Datos de prueba y resultado esperado

La prueba agrega cinco ordenes (801 a 805) a las tres que ya existen (701 a 703):

| id_orden | fecha | estado inicial | Que ocurre |
|---|---|---|---|
| 801 | 2026-08-01 | Recibida | se archiva |
| 802 | 2026-10-15 | Cancelada | se archiva |
| 803 | 2026-11-25 | Recibida | se queda (cerrada hace menos de 30 dias) |
| 804 | 2026-05-01 | Pendiente | paso 1 la cancela y se archiva como `Cancelada` |
| 805 | 2026-11-20 | Pendiente | se queda |

Conteos que debe mostrar la prueba:

| momento | vivas | historial | total |
|---|---|---|---|
| antes | 8 | 0 | 8 |
| despues | 5 | 3 | 8 |

Comprobaciones (si alguna falla, la prueba aborta y el contenedor termina con error):

- **Ninguna fila se perdio**: `vivas + historial` es igual antes y despues (8 = 8).
- **Ninguna se duplico**: el `JOIN` entre `orden_reposicion` y el historial por `id_orden` devuelve 0 renglones
  (ademas, `id_orden` es llave primaria del historial).
- **El reparto es el esperado**: historial = {801, 802, 804}; ordenes de prueba que siguen vivas = {803, 805}.

Salida esperada al final: `OK 2.4: total 8 = 8; historial = {801,802,804}; vivas de prueba = {803,805}; ninguna duplicada`
y, tras el `ROLLBACK`, `OK 2.4: tras el ROLLBACK no quedan ordenes de prueba ni historial`.
