# Parte 3. Consultas SQL (ejercicio 3.1) — Farmacia VitalMed

# Lote 1 — proyección, condiciones, agregadas y agrupación

Cada consulta está también como archivo en `consultas/` para que el contenedor la ejecute.
Los **resultados esperados** se calcularon a mano con los datos de `grupo.txt`; en cada consulta, «Resultado en la base» es lo que devolvió PostgreSQL en pgAdmin (capturas `q01.png` a `q27.png` en `evidencias/`).

| Tema | Consultas de este lote | Mínimo pedido |
|---|---|---|
| Proyección, duplicados y orden | 01, 02 | 2 |
| Condiciones | 03, 04, 05 | 3 |
| Funciones agregadas | 06, 07 | 2 |
| Agrupación | 08, 09, 10 | 3 |

---

## Consulta 01 — Proyección, duplicados y orden

* **Pregunta del dominio:** ¿Qué medicamentos distintos se han vendido alguna vez?
* **Archivo:** `consultas/01-proyeccion-distinct.sql`
* **Sentencia:**
  ```sql
  SELECT DISTINCT id_medicamento
  FROM detalle_venta
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (5 filas):**
  ```text
  101, 102, 103, 104, 105
  ```
* **Resultado en la base:** 101, 102, 103, 104, 105 (5 filas).
* **Captura:** ![Consulta 01](evidencias/q01.png)
* **Por qué es correcto:** Sin DISTINCT la consulta devuelve 6 filas porque el 101 se vendió en dos tickets (501 y 502); con DISTINCT quedan 5. Comprobado contando a mano las 6 líneas de `detalle_venta`.

---

## Consulta 02 — Proyección, duplicados y orden

* **Pregunta del dominio:** ¿Cómo se ordena el catálogo por tipo de venta y, dentro de cada tipo, del medicamento más caro al más barato?
* **Archivo:** `consultas/02-orden-dos-columnas.sql`
* **Sentencia:**
  ```sql
  SELECT tipo_venta, nombre, marca, costo
  FROM medicamento
  ORDER BY tipo_venta ASC, costo DESC;
  ```
* **Resultado esperado (5 filas):**
  ```text
  Libre / Loratadina 10mg / Clarityne / 110.00
  Libre / Ibuprofeno 400mg / Advil / 92.00
  Libre / Paracetamol 500mg / Tempra / 65.00
  Receta / Losartan 50mg / Cozaar / 230.00
  Receta / Amoxicilina 500mg / Amoxil / 145.00
  ```
* **Resultado en la base:** Libre: Loratadina 110.00, Ibuprofeno 92.00, Paracetamol 65.00; Receta: Losartan 230.00, Amoxicilina 145.00 (5 filas).
* **Captura:** ![Consulta 02](evidencias/q02.png)
* **Por qué es correcto:** Hay 3 medicamentos 'Libre' y 2 'Receta' en `grupo.txt`; 'Libre' va antes que 'Receta' alfabéticamente y los costos de cada grupo bajan de mayor a menor.

---

## Consulta 03 — Condiciones (LIKE)

* **Pregunta del dominio:** ¿Qué medicamentos tienen «cilina» en su nombre (antibióticos tipo penicilina)?
* **Archivo:** `consultas/03-condicion-like.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, nombre
  FROM medicamento
  WHERE nombre LIKE '%cilina%';
  ```
* **Resultado esperado (1 fila):**
  ```text
  102 / Amoxicilina 500mg
  ```
* **Resultado en la base:** 102, Amoxicilina 500mg (1 fila).
* **Captura:** ![Consulta 03](evidencias/q03.png)
* **Por qué es correcto:** De los 5 nombres del catálogo, solo «Amoxicilina 500mg» contiene esa cadena. `LIKE` distingue mayúsculas en PostgreSQL; con `ILIKE` el resultado sería el mismo.

---

## Consulta 04 — Condiciones (BETWEEN e IN)

* **Pregunta del dominio:** ¿Qué medicamentos de las marcas Advil, Cozaar o Tempra caducan en el primer semestre de 2027?
* **Archivo:** `consultas/04-condicion-between-in.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, nombre, marca, caducidad
  FROM medicamento
  WHERE marca IN ('Advil', 'Cozaar', 'Tempra')
    AND caducidad BETWEEN '2027-01-01' AND '2027-06-30'
  ORDER BY caducidad;
  ```
* **Resultado esperado (2 filas):**
  ```text
  105 / Losartan 50mg / Cozaar / 2027-03-01
  103 / Ibuprofeno 400mg / Advil / 2027-05-20
  ```
* **Resultado en la base:** 105 Losartan 50mg (2027-03-01) y 103 Ibuprofeno 400mg (2027-05-20) (2 filas).
* **Captura:** ![Consulta 04](evidencias/q04.png)
* **Por qué es correcto:** Las tres marcas son los medicamentos 101, 103 y 105; el 101 caduca el 2027-08-30 (fuera del rango). `BETWEEN` incluye los dos extremos.

---

## Consulta 05 — Condiciones (manejo de NULL)

* **Pregunta del dominio:** ¿Qué personas no tienen apellido materno registrado?
* **Archivo:** `consultas/05-condicion-null.sql`
* **Sentencia:**
  ```sql
  SELECT id_persona, nombre_pila, ap_paterno
  FROM persona
  WHERE ap_materno IS NULL;
  ```
* **Resultado esperado (1 fila):**
  ```text
  8 / David / Morales
  ```
* **Resultado en la base:** 8, David Morales (1 fila).
* **Captura:** ![Consulta 05](evidencias/q05.png)
* **Por qué es correcto:** Solo David Morales tiene `ap_materno` nulo en los datos. Con `ap_materno = NULL` se obtendrían 0 filas, y con `ap_materno <> 'Ruiz'` se obtendrían 6 (no 7), porque la comparación con NULL no es verdadera y David queda fuera.

---

## Consulta 06 — Funciones agregadas (COUNT y nulos)

* **Pregunta del dominio:** ¿Cuántas personas hay registradas y cuántas de ellas tienen apellido materno?
* **Archivo:** `consultas/06-agregada-count-nulos.sql`
* **Sentencia:**
  ```sql
  SELECT COUNT(*)           AS total_personas,
         COUNT(ap_materno) AS con_apellido_materno
  FROM persona;
  ```
* **Resultado esperado (1 fila):**
  ```text
  8 / 7
  ```
* **Resultado en la base:** total_personas = 8, con_apellido_materno = 7 (1 fila).
* **Captura:** ![Consulta 06](evidencias/q06.png)
* **Por qué es correcto:** `COUNT(*)` cuenta filas (8) y `COUNT(columna)` ignora los NULL (7). Coincide con el conteo manual de la tabla `persona`.

---

## Consulta 07 — Funciones agregadas (SUM, AVG, MIN, MAX)

* **Pregunta del dominio:** ¿Cuánto se ha vendido en total y cuál es el precio unitario promedio, mínimo y máximo de las líneas de venta?
* **Archivo:** `consultas/07-agregada-sum-avg-min-max.sql`
* **Sentencia:**
  ```sql
  SELECT SUM(cantidad * precio_unitario)  AS total_vendido,
         ROUND(AVG(precio_unitario), 2)   AS precio_promedio,
         MIN(precio_unitario)             AS precio_minimo,
         MAX(precio_unitario)             AS precio_maximo
  FROM detalle_venta;
  ```
* **Resultado esperado (1 fila):**
  ```text
  992.00 / 117.83 / 65.00 / 230.00
  ```
* **Resultado en la base:** total_vendido = 992.00, precio_promedio = 117.83, precio_minimo = 65.00, precio_maximo = 230.00 (1 fila).
* **Captura:** ![Consulta 07](evidencias/q07.png)
* **Por qué es correcto:** Suma a mano de las 6 líneas: 130 + 92 + 145 + 65 + 330 + 230 = 992. Promedio de los precios: 707 / 6 = 117.83.

---

## Consulta 08 — Agrupación (GROUP BY)

* **Pregunta del dominio:** ¿Cuántas ventas ha realizado cada empleado?
* **Archivo:** `consultas/08-agrupacion-group-by.sql`
* **Sentencia:**
  ```sql
  SELECT id_empleado, COUNT(*) AS ventas
  FROM venta
  GROUP BY id_empleado
  ORDER BY id_empleado;
  ```
* **Resultado esperado (3 filas):**
  ```text
  6 / 2
  7 / 1
  8 / 1
  ```
* **Resultado en la base:** Empleado 6: 2 ventas, empleado 7: 1 venta, empleado 8: 1 venta (3 filas).
* **Captura:** ![Consulta 08](evidencias/q08.png)
* **Por qué es correcto:** La tabla `venta` tiene 4 filas: 501 y 502 son del empleado 6, la 503 del 7 y la 504 del 8.

---

## Consulta 09 — Agrupación (GROUP BY con HAVING)

* **Pregunta del dominio:** ¿Qué medicamentos se han vendido en 3 piezas o más en total?
* **Archivo:** `consultas/09-agrupacion-having.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, SUM(cantidad) AS piezas
  FROM detalle_venta
  GROUP BY id_medicamento
  HAVING SUM(cantidad) >= 3
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (2 filas):**
  ```text
  101 / 3
  104 / 3
  ```
* **Resultado en la base:** 101: 3 piezas, 104: 3 piezas (2 filas).
* **Captura:** ![Consulta 09](evidencias/q09.png)
* **Por qué es correcto:** Piezas por medicamento: 101 → 2 + 1 = 3, 104 → 3, y los demás 1. Diferencia con WHERE: `WHERE cantidad >= 3` filtra líneas antes de agrupar y solo dejaría al 104 (1 fila); `HAVING` filtra el total de cada grupo y deja también al 101.

---

## Consulta 10 — Agrupación (GROUP BY sobre varias tablas)

* **Pregunta del dominio:** ¿Cuánto ha vendido cada sucursal, según la sucursal donde trabaja el empleado que hizo la venta?
* **Archivo:** `consultas/10-agrupacion-por-sucursal.sql`
* **Sentencia:**
  ```sql
  SELECT s.nombre AS sucursal,
         SUM(d.cantidad * d.precio_unitario) AS total_vendido
  FROM sucursal s
  JOIN empleado e       ON e.id_sucursal = s.id_sucursal
  JOIN venta v          ON v.id_empleado = e.id_persona
  JOIN detalle_venta d  ON d.id_venta = v.id_venta
  GROUP BY s.nombre
  ORDER BY total_vendido DESC;
  ```
* **Resultado esperado (2 filas):**
  ```text
  VitalMed Centro / 662.00
  VitalMed Norte / 330.00
  ```
* **Resultado en la base:** VitalMed Centro 662.00, VitalMed Norte 330.00 (2 filas).
* **Captura:** ![Consulta 10](evidencias/q10.png)
* **Por qué es correcto:** Centro: empleados 6 y 8 → ventas 501 (222) + 502 (210) + 504 (230) = 662. Norte: empleado 7 → venta 503 = 330. La suma, 992, coincide con la consulta 07. VitalMed Sur no aparece porque no tiene empleados: una reunión interna pierde esa fila y una externa (LEFT JOIN) la conservaría con NULL.

---


# Lote 2 — reuniones, conjuntos, subconsultas y consultas analíticas

| Tema | Consultas | Mínimo pedido |
|---|---|---|
| Reunión (interna, externa, consigo misma, 3 o más tablas) | 11, 12, 13, 14 | 4 |
| Operaciones de conjuntos | 15, 16 | 2 |
| Subconsultas en WHERE (IN, escalar, ALL) | 17, 18, 19 | 3 |
| Subconsultas en FROM | 20, 21 | 2 |
| Subconsultas correlacionadas (EXISTS, NOT EXISTS, «todos») | 22, 23, 24 | 3 |
| Consultas analíticas (WITH + ventanas) | 25, 26, 27 | 3 |

---

## Consulta 11 — Reunión interna

* **Pregunta del dominio:** ¿Qué órdenes de reposición existen y de qué medicamento y estado son?
* **Archivo:** `consultas/11-reunion-interna.sql`
* **Sentencia:**
  ```sql
  SELECT o.id_orden, m.nombre AS medicamento, o.estado
  FROM medicamento m
  JOIN orden_reposicion o ON o.id_medicamento = m.id_medicamento
  ORDER BY o.id_orden;
  ```
* **Resultado esperado (3 filas):**
  ```text
  701 / Amoxicilina 500mg / Pendiente
  702 / Paracetamol 500mg / Enviada
  703 / Losartan 50mg / Pendiente
  ```
* **Resultado en la base:** 701 Amoxicilina 500mg Pendiente; 702 Paracetamol 500mg Enviada; 703 Losartan 50mg Pendiente (3 filas).
* **Captura:** ![Consulta 11](evidencias/q11.png)
* **Por qué es correcto:** Hay 3 órdenes en `orden_reposicion` y cada una apunta a un medicamento. La reunión interna pierde los medicamentos 103 (Ibuprofeno) y 104 (Loratadina), que no tienen ninguna orden; una reunión externa desde `medicamento` los conservaría con NULL.

---

## Consulta 12 — Reunión externa

* **Pregunta del dominio:** ¿Cuántas ventas ha registrado cada sucursal, incluyendo las que no tienen ninguna?
* **Archivo:** `consultas/12-reunion-externa.sql`
* **Sentencia:**
  ```sql
  SELECT s.nombre AS sucursal, COUNT(v.id_venta) AS ventas
  FROM sucursal s
  LEFT JOIN empleado e ON e.id_sucursal = s.id_sucursal
  LEFT JOIN venta v    ON v.id_empleado = e.id_persona
  GROUP BY s.id_sucursal, s.nombre
  ORDER BY s.id_sucursal;
  ```
* **Resultado esperado (3 filas):**
  ```text
  VitalMed Centro / 3
  VitalMed Norte / 1
  VitalMed Sur / 0
  ```
* **Resultado en la base:** VitalMed Centro 3, VitalMed Norte 1, VitalMed Sur 0 (3 filas).
* **Captura:** ![Consulta 12](evidencias/q12.png)
* **Por qué es correcto:** Centro tiene los empleados 6 y 8 (ventas 501, 502 y 504 = 3); Norte tiene el empleado 7 (venta 503 = 1); Sur no tiene empleados. Con reuniones internas (como en la consulta 10) Sur desaparece; con LEFT JOIN aparece con 0 porque `COUNT(v.id_venta)` no cuenta los NULL.

---

## Consulta 13 — Reunión de una tabla consigo misma

* **Pregunta del dominio:** ¿Qué parejas de empleados trabajan en la misma sucursal?
* **Archivo:** `consultas/13-reunion-consigo-misma.sql`
* **Sentencia:**
  ```sql
  SELECT e1.id_persona AS empleado_1, e1.puesto AS puesto_1,
         e2.id_persona AS empleado_2, e2.puesto AS puesto_2,
         e1.id_sucursal
  FROM empleado e1
  JOIN empleado e2 ON e1.id_sucursal = e2.id_sucursal
                  AND e1.id_persona < e2.id_persona
  ORDER BY e1.id_persona;
  ```
* **Resultado esperado (1 fila):**
  ```text
  6 / Farmaceutico / 8 / Encargado / 1
  ```
* **Resultado en la base:** Empleado 6 (Farmaceutico) y empleado 8 (Encargado), sucursal 1 (1 fila).
* **Captura:** ![Consulta 13](evidencias/q13.png)
* **Por qué es correcto:** Solo los empleados 6 y 8 comparten sucursal (la 1). La condición `e1.id_persona < e2.id_persona` evita que la pareja salga dos veces o que un empleado se empareje consigo mismo.

---

## Consulta 14 — Reunión de tres o más tablas

* **Pregunta del dominio:** ¿Qué se pidió en cada orden de reposición: sucursal, medicamento, proveedor, cantidad y estado?
* **Archivo:** `consultas/14-reunion-cuatro-tablas.sql`
* **Sentencia:**
  ```sql
  SELECT o.id_orden, s.nombre AS sucursal, m.nombre AS medicamento,
         p.nombre AS proveedor, o.cantidad_solicitada, o.estado
  FROM orden_reposicion o
  JOIN sucursal s    ON s.id_sucursal = o.id_sucursal
  JOIN medicamento m ON m.id_medicamento = o.id_medicamento
  JOIN proveedor p   ON p.id_proveedor = o.id_proveedor
  ORDER BY o.id_orden;
  ```
* **Resultado esperado (3 filas):**
  ```text
  701 / VitalMed Centro / Amoxicilina 500mg / Distribuidora Farmaceutica del Centro / 30 / Pendiente
  702 / VitalMed Norte / Paracetamol 500mg / MedSupply Mexico / 50 / Enviada
  703 / VitalMed Sur / Losartan 50mg / Distribuidora Farmaceutica del Centro / 20 / Pendiente
  ```
* **Resultado en la base:** 701 VitalMed Centro / Amoxicilina 500mg / Distribuidora Farmaceutica del Centro / 30 / Pendiente; 702 VitalMed Norte / Paracetamol 500mg / MedSupply Mexico / 50 / Enviada; 703 VitalMed Sur / Losartan 50mg / Distribuidora Farmaceutica del Centro / 20 / Pendiente (3 filas).
* **Captura:** ![Consulta 14](evidencias/q14.png)
* **Por qué es correcto:** Se contrastó con las 3 filas de `orden_reposicion` en `grupo.txt`: sucursal 1, 2 y 3; medicamentos 102, 101 y 105; proveedores 1, 2 y 1. Las cuatro reuniones son por llave foránea, así que no se pierde ni se duplica ninguna fila.

---

## Consulta 15 — Operaciones de conjuntos (UNION)

* **Pregunta del dominio:** ¿Qué números de teléfono hay registrados, tanto de personas como de proveedores?
* **Archivo:** `consultas/15-conjuntos-union.sql`
* **Sentencia:**
  ```sql
  SELECT telefono FROM persona
  UNION
  SELECT telefono FROM telefono_proveedor
  ORDER BY telefono;
  ```
* **Resultado esperado (12 filas):**
  ```text
  5512345601 ... 5512345608 (8 teléfonos de personas)
  5550011001, 5550011002, 5550022001, 5550033001 (4 de proveedores)
  ```
* **Resultado en la base:** 12 teléfonos distintos: 5512345601 a 5512345608 (personas) y 5550011001, 5550011002, 5550022001, 5550033001 (proveedores) (12 filas).
* **Captura:** ![Consulta 15](evidencias/q15.png)
* **Por qué es correcto:** 8 teléfonos de personas + 4 de proveedores = 12, y ninguno se repite. `UNION` elimina duplicados; si hubiera un teléfono en ambas tablas, `UNION ALL` lo mostraría dos veces y `UNION` una.

---

## Consulta 16 — Operaciones de conjuntos (EXCEPT)

* **Pregunta del dominio:** ¿Qué medicamentos no tienen ninguna orden de reposición?
* **Archivo:** `consultas/16-conjuntos-except.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento FROM medicamento
  EXCEPT
  SELECT id_medicamento FROM orden_reposicion
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (2 filas):**
  ```text
  103
  104
  ```
* **Resultado en la base:** 103 y 104 (2 filas).
* **Captura:** ![Consulta 16](evidencias/q16.png)
* **Por qué es correcto:** El catálogo tiene 101 a 105 y las órdenes cubren 101, 102 y 105; quedan 103 y 104.

---

## Consulta 17 — Subconsulta en WHERE (IN, varias filas)

* **Pregunta del dominio:** ¿Qué medicamentos se han vendido en ventas que tuvieron receta?
* **Archivo:** `consultas/17-subconsulta-in.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, nombre
  FROM medicamento
  WHERE id_medicamento IN (
      SELECT d.id_medicamento
      FROM detalle_venta d
      WHERE d.id_venta IN (SELECT id_venta FROM receta))
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (3 filas):**
  ```text
  101 / Paracetamol 500mg
  102 / Amoxicilina 500mg
  105 / Losartan 50mg
  ```
* **Resultado en la base:** 101 Paracetamol 500mg, 102 Amoxicilina 500mg, 105 Losartan 50mg (3 filas).
* **Captura:** ![Consulta 17](evidencias/q17.png)
* **Por qué es correcto:** Las ventas con receta son la 502 (medicamentos 102 y 101) y la 504 (105). Las dos subconsultas devuelven varias filas, por eso se usa `IN` y no `=`.

---

## Consulta 18 — Subconsulta en WHERE (una sola fila)

* **Pregunta del dominio:** ¿Qué medicamentos cuestan más que el costo promedio del catálogo?
* **Archivo:** `consultas/18-subconsulta-escalar.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, nombre, costo
  FROM medicamento
  WHERE costo > (SELECT AVG(costo) FROM medicamento)
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (2 filas):**
  ```text
  102 / Amoxicilina 500mg / 145.00
  105 / Losartan 50mg / 230.00
  ```
* **Resultado en la base:** 102 Amoxicilina 500mg (145.00) y 105 Losartan 50mg (230.00) (2 filas).
* **Captura:** ![Consulta 18](evidencias/q18.png)
* **Por qué es correcto:** Costo promedio: (65 + 145 + 92 + 110 + 230) / 5 = 128.40. Solo 145 y 230 lo superan. La subconsulta devuelve una única fila y una única columna, por eso puede compararse con `>`.

---

## Consulta 19 — Subconsulta en WHERE (ALL)

* **Pregunta del dominio:** ¿Qué medicamentos cuestan menos que todos los medicamentos de receta?
* **Archivo:** `consultas/19-subconsulta-all.sql`
* **Sentencia:**
  ```sql
  SELECT id_medicamento, nombre, costo
  FROM medicamento
  WHERE costo < ALL (SELECT costo FROM medicamento WHERE tipo_venta = 'Receta')
  ORDER BY id_medicamento;
  ```
* **Resultado esperado (3 filas):**
  ```text
  101 / Paracetamol 500mg / 65.00
  103 / Ibuprofeno 400mg / 92.00
  104 / Loratadina 10mg / 110.00
  ```
* **Resultado en la base:** 101 Paracetamol 500mg (65.00), 103 Ibuprofeno 400mg (92.00), 104 Loratadina 10mg (110.00) (3 filas).
* **Captura:** ![Consulta 19](evidencias/q19.png)
* **Por qué es correcto:** Los de receta cuestan 145 y 230, así que hay que costar menos de 145. Quedan 65, 92 y 110. Con `ANY` en lugar de `ALL` bastaría costar menos que 230 y entrarían también los 145 de Amoxicilina.

---

## Consulta 20 — Subconsulta en FROM (tabla derivada)

* **Pregunta del dominio:** ¿Cuál es el ticket promedio de las ventas de cada empleado?
* **Archivo:** `consultas/20-subconsulta-from-promedio.sql`
* **Sentencia:**
  ```sql
  SELECT t.id_empleado, ROUND(AVG(t.total_venta), 2) AS ticket_promedio
  FROM (
      SELECT v.id_venta, v.id_empleado,
             SUM(d.cantidad * d.precio_unitario) AS total_venta
      FROM venta v
      JOIN detalle_venta d ON d.id_venta = v.id_venta
      GROUP BY v.id_venta, v.id_empleado) t
  GROUP BY t.id_empleado
  ORDER BY t.id_empleado;
  ```
* **Resultado esperado (3 filas):**
  ```text
  6 / 216.00
  7 / 330.00
  8 / 230.00
  ```
* **Resultado en la base:** Empleado 6: 216.00, empleado 7: 330.00, empleado 8: 230.00 (3 filas).
* **Captura:** ![Consulta 20](evidencias/q20.png)
* **Por qué es correcto:** Tickets: 501 = 222 y 502 = 210 (empleado 6, promedio 216); 503 = 330 (empleado 7); 504 = 230 (empleado 8). Una consulta simple no puede promediar una suma (`AVG(SUM(...))` no es válido); hace falta calcular primero el total de cada venta en una tabla derivada.

---

## Consulta 21 — Subconsulta en FROM (tabla derivada)

* **Pregunta del dominio:** ¿Qué ventas superan el ticket promedio de la farmacia?
* **Archivo:** `consultas/21-subconsulta-from-sobre-promedio.sql`
* **Sentencia:**
  ```sql
  SELECT t.id_venta, t.total_venta
  FROM (SELECT id_venta, SUM(cantidad * precio_unitario) AS total_venta
        FROM detalle_venta
        GROUP BY id_venta) t
  WHERE t.total_venta > (
      SELECT AVG(x.total_venta)
      FROM (SELECT SUM(cantidad * precio_unitario) AS total_venta
            FROM detalle_venta
            GROUP BY id_venta) x)
  ORDER BY t.id_venta;
  ```
* **Resultado esperado (1 fila):**
  ```text
  503 / 330.00
  ```
* **Resultado en la base:** Venta 503 con total 330.00 (1 fila).
* **Captura:** ![Consulta 21](evidencias/q21.png)
* **Por qué es correcto:** Tickets: 222, 210, 330 y 230; promedio = 992 / 4 = 248. Solo el 330 lo supera.

---

## Consulta 22 — Subconsulta correlacionada (EXISTS)

* **Pregunta del dominio:** ¿Qué empleados han atendido alguna venta con receta?
* **Archivo:** `consultas/22-correlacionada-exists.sql`
* **Sentencia:**
  ```sql
  SELECT e.id_persona, e.puesto
  FROM empleado e
  WHERE EXISTS (
      SELECT 1
      FROM venta v
      JOIN receta r ON r.id_venta = v.id_venta
      WHERE v.id_empleado = e.id_persona)
  ORDER BY e.id_persona;
  ```
* **Resultado esperado (2 filas):**
  ```text
  6 / Farmaceutico
  8 / Encargado
  ```
* **Resultado en la base:** Empleado 6 (Farmaceutico) y empleado 8 (Encargado) (2 filas).
* **Captura:** ![Consulta 22](evidencias/q22.png)
* **Por qué es correcto:** Las ventas con receta son la 502 (empleado 6) y la 504 (empleado 8); el empleado 7 solo atendió la 503, sin receta.

---

## Consulta 23 — Subconsulta correlacionada (NOT EXISTS)

* **Pregunta del dominio:** ¿Qué proveedores no tienen ninguna orden de reposición?
* **Archivo:** `consultas/23-correlacionada-not-exists.sql`
* **Sentencia:**
  ```sql
  SELECT p.id_proveedor, p.nombre
  FROM proveedor p
  WHERE NOT EXISTS (
      SELECT 1 FROM orden_reposicion o
      WHERE o.id_proveedor = p.id_proveedor);
  ```
* **Resultado esperado (1 fila):**
  ```text
  3 / BioFarma Nacional
  ```
* **Resultado en la base:** 3, BioFarma Nacional (1 fila).
* **Captura:** ![Consulta 23](evidencias/q23.png)
* **Por qué es correcto:** Las órdenes 701 y 703 son del proveedor 1 y la 702 del proveedor 2; el proveedor 3 no aparece en ninguna.

---

## Consulta 24 — Subconsulta correlacionada (pregunta con «todos»)

* **Pregunta del dominio:** ¿Qué proveedores suministran todos los medicamentos que almacena la sucursal Sur (id 3)?
* **Archivo:** `consultas/24-correlacionada-todos.sql`
* **Sentencia:**
  ```sql
  SELECT p.id_proveedor, p.nombre
  FROM proveedor p
  WHERE NOT EXISTS (
      SELECT 1
      FROM almacena a
      WHERE a.id_sucursal = 3
        AND NOT EXISTS (
            SELECT 1 FROM suministra s
            WHERE s.id_proveedor = p.id_proveedor
              AND s.id_medicamento = a.id_medicamento));
  ```
* **Resultado esperado (1 fila):**
  ```text
  1 / Distribuidora Farmaceutica del Centro
  ```
* **Resultado en la base:** 1, Distribuidora Farmaceutica del Centro (1 fila).
* **Captura:** ![Consulta 24](evidencias/q24.png)
* **Por qué es correcto:** Sur solo almacena el medicamento 105, y solo el proveedor 1 lo suministra (a 165.00).

---

## Consulta 25 — Consulta analítica (WITH y función de ventana)

* **Pregunta del dominio:** ¿Cuánto se vendió cada día y cuánto lleva acumulado?
* **Archivo:** `consultas/25-analitica-with-acumulado.sql`
* **Sentencia:**
  ```sql
  WITH ventas_dia AS (
      SELECT v.fecha::date AS dia,
             SUM(d.cantidad * d.precio_unitario) AS total
      FROM venta v
      JOIN detalle_venta d ON d.id_venta = v.id_venta
      GROUP BY v.fecha::date)
  SELECT dia, total,
         SUM(total) OVER (ORDER BY dia) AS acumulado
  FROM ventas_dia
  ORDER BY dia;
  ```
* **Resultado esperado (3 filas):**
  ```text
  2026-11-10 / 432.00 / 432.00
  2026-11-11 / 330.00 / 762.00
  2026-11-12 / 230.00 / 992.00
  ```
* **Resultado en la base:** 2026-11-10: total 432.00, acumulado 432.00; 2026-11-11: 330.00 y 762.00; 2026-11-12: 230.00 y 992.00 (3 filas).
* **Captura:** ![Consulta 25](evidencias/q25.png)
* **Por qué es correcto:** El 10 de nov. se vendieron los tickets 501 (222) y 502 (210) = 432; el 11, el 503 (330); el 12, el 504 (230). El acumulado final, 992, coincide con el total de la consulta 07.

---

## Consulta 26 — Consulta analítica (RANK)

* **Pregunta del dominio:** ¿Cómo se clasifican los medicamentos según las piezas vendidas?
* **Archivo:** `consultas/26-analitica-rank.sql`
* **Sentencia:**
  ```sql
  SELECT m.nombre, SUM(d.cantidad) AS piezas,
         RANK() OVER (ORDER BY SUM(d.cantidad) DESC) AS lugar
  FROM medicamento m
  JOIN detalle_venta d ON d.id_medicamento = m.id_medicamento
  GROUP BY m.id_medicamento, m.nombre
  ORDER BY lugar, m.nombre;
  ```
* **Resultado esperado (5 filas):**
  ```text
  Loratadina 10mg / 3 / 1
  Paracetamol 500mg / 3 / 1
  Amoxicilina 500mg / 1 / 3
  Ibuprofeno 400mg / 1 / 3
  Losartan 50mg / 1 / 3
  ```
* **Resultado en la base:** Loratadina 10mg (3 piezas, lugar 1), Paracetamol 500mg (3, lugar 1), Amoxicilina 500mg (1, lugar 3), Ibuprofeno 400mg (1, lugar 3), Losartan 50mg (1, lugar 3) (5 filas).
* **Captura:** ![Consulta 26](evidencias/q26.png)
* **Por qué es correcto:** Piezas: 101 = 3 (2 + 1), 104 = 3, y 102, 103 y 105 = 1 cada uno. `RANK` deja huecos tras un empate: dos en el lugar 1 y el siguiente es el 3 (con `DENSE_RANK` sería el 2).

---

## Consulta 27 — Consulta analítica (ventana con PARTITION BY)

* **Pregunta del dominio:** ¿Cuánto más caro compramos cada medicamento a cada proveedor frente al proveedor más barato de ese mismo medicamento?
* **Archivo:** `consultas/27-analitica-particion.sql`
* **Sentencia:**
  ```sql
  SELECT s.id_medicamento, p.nombre AS proveedor, s.precio_compra,
         MIN(s.precio_compra) OVER (PARTITION BY s.id_medicamento) AS precio_minimo,
         s.precio_compra - MIN(s.precio_compra)
             OVER (PARTITION BY s.id_medicamento) AS diferencia
  FROM suministra s
  JOIN proveedor p ON p.id_proveedor = s.id_proveedor
  ORDER BY s.id_medicamento, s.precio_compra;
  ```
* **Resultado esperado (7 filas):**
  ```text
  101 / MedSupply Mexico / 40.00 / 40.00 / 0.00
  101 / Distribuidora Farmaceutica del Centro / 42.00 / 40.00 / 2.00
  102 / Distribuidora Farmaceutica del Centro / 98.00 / 98.00 / 0.00
  102 / BioFarma Nacional / 102.00 / 98.00 / 4.00
  103 / MedSupply Mexico / 60.00 / 60.00 / 0.00
  104 / BioFarma Nacional / 72.00 / 72.00 / 0.00
  105 / Distribuidora Farmaceutica del Centro / 165.00 / 165.00 / 0.00
  ```
* **Resultado en la base:** 7 filas; diferencia 2.00 para el 101 con Distribuidora Farmaceutica del Centro, 4.00 para el 102 con BioFarma Nacional y 0.00 en las demás.
* **Captura:** ![Consulta 27](evidencias/q27.png)
* **Por qué es correcto:** Hay 7 renglones en `suministra`. Dos medicamentos tienen dos proveedores: 101 (40 y 42, diferencia 2) y 102 (98 y 102, diferencia 4); en los demás el único proveedor es el mínimo. A diferencia de `GROUP BY`, la ventana conserva los 7 renglones.

---
