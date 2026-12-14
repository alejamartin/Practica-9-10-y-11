# Ejercicio 3.3 - Rendimiento

Gestor: PostgreSQL 16 en Docker. Dominio: ventas de la farmacia VitalMed.
Script completo: [`rendimiento.sql`](rendimiento.sql). Todos los números de abajo son los que devolvió nuestra base
en una sola ejecución en nuestra computadora, así que sirven para comparar entre sí y pueden variar un poco en otra
corrida. Se usó `SET max_parallel_workers_per_gather = 0` para que los planes sean repetibles.

## La tabla y la consulta

Tabla `detalle_venta_masivo` con **300 000 renglones** (id_venta, no_linea, id_medicamento, id_sucursal, fecha,
cantidad, precio_unitario). Hay 2 000 medicamentos distintos repartidos de forma uniforme: el medicamento 777 aparece
en **150 renglones** (0.05 % de la tabla).

```sql
SELECT * FROM detalle_venta_masivo WHERE id_medicamento = 777;
```

## 1. Plan antes del índice

```
 Seq Scan on detalle_venta_masivo  (cost=0.00..5956.00 rows=149 width=29) (actual time=0.062..18.792 rows=150 loops=1)
   Filter: (id_medicamento = 777)
   Rows Removed by Filter: 299850
 Planning Time: 0.330 ms
 Execution Time: 18.885 ms
```

Lee los 300 000 renglones y descarta 299 850. **Tiempo: 18.885 ms.**

## 2. Plan después del índice

```sql
CREATE INDEX idx_dvm_medicamento ON detalle_venta_masivo (id_medicamento);
ANALYZE detalle_venta_masivo;
```

```
 Bitmap Heap Scan on detalle_venta_masivo  (cost=5.58..475.92 rows=149 width=29) (actual time=0.163..0.414 rows=150 loops=1)
   Recheck Cond: (id_medicamento = 777)
   Heap Blocks: exact=150
   ->  Bitmap Index Scan on idx_dvm_medicamento  (cost=0.00..5.54 rows=149 width=0) (actual time=0.105..0.105 rows=150 loops=1)
         Index Cond: (id_medicamento = 777)
 Planning Time: 0.672 ms
 Execution Time: 0.570 ms
```

**Tiempo: 0.570 ms.** Crear el índice tardó 150 ms.

## 3. Qué cambió y cuánto mejoró

- El operador pasó de **Seq Scan** a **Bitmap Index Scan** (más el Bitmap Heap Scan que lee las páginas).
  Ya no recorre toda la tabla: el índice indica qué páginas contienen el medicamento 777 y solo se leen 150 bloques.
- El costo estimado bajó de 5956 a 475.92.
- El tiempo de ejecución mejoró **18.885 / 0.570 ≈ 33 veces**.
- Es un Bitmap y no un Index Scan simple porque los 150 renglones están repartidos por toda la tabla (uno por página,
  `Heap Blocks: exact=150`). El bitmap ordena las páginas antes de leerlas.

## 4. Una consulta que no aprovecha el índice

```sql
SELECT * FROM detalle_venta_masivo WHERE id_medicamento + 1 = 778;
```

```
 Seq Scan on detalle_venta_masivo  (cost=0.00..6706.00 rows=1500 width=29) (actual time=0.058..21.053 rows=150 loops=1)
   Filter: ((id_medicamento + 1) = 778)
   Rows Removed by Filter: 299850
 Planning Time: 0.037 ms
 Execution Time: 21.077 ms
```

Devuelve exactamente las mismas 150 filas, pero **vuelve al Seq Scan (21.077 ms)**. El índice está construido sobre el
valor de `id_medicamento`, y aquí la condición se aplica a la expresión `id_medicamento + 1`, que el índice no
contiene, así que el gestor no puede buscarla en él. Además, la estimación fue de 1 500 filas contra 150 reales,
porque no tiene estadísticas de la expresión. Se arregla escribiendo `id_medicamento = 777` o creando un índice
sobre la expresión.

## 5. El costo del índice

| Concepto | Sin índice | Con índice |
|----------|-----------|------------|
| `INSERT` de 100 000 renglones | 193.232 ms | 365.705 ms |
| Espacio de la tabla | 17 MB | 17 MB |
| Espacio del índice | - | 4 048 kB |

- El `INSERT` masivo tardó **≈ 1.9 veces más** con el índice (172 ms extra para 100 000 renglones), porque cada fila
  nueva también debe insertarse en el índice.
- El índice ocupa 4 048 kB, cerca de la cuarta parte de lo que ocupa la tabla.
- Los dos `INSERT` se hicieron dentro de `BEGIN ... ROLLBACK` para no cambiar la tabla entre mediciones.

**Conclusión.** Con una consulta muy selectiva (150 de 300 000 renglones) el índice vale la pena: la lectura es
33 veces más rápida y las cargas masivas cuestan casi el doble. Si la tabla se leyera poco y se cargara mucho, no
convendría.

`EXPLAIN` no es parte de ANSI SQL y su salida cambia con cada gestor.
