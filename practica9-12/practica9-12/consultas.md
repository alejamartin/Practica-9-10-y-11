# Parte 3. Consultas SQL (lote 1 de 3.1) — Farmacia VitalMed

Cada consulta está también como archivo en `consultas/` para que el contenedor la ejecute.
Los **resultados esperados** se calcularon a mano con los datos de `grupo.txt`; en cada consulta, «Resultado en la base» es lo que devolvió PostgreSQL en pgAdmin (capturas `q01.png` a `q10.png` en `evidencias/`).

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
