# Parte 1. Cálculo relacional — Farmacia VitalMed

Base: `vitalmed_db` (PostgreSQL 17 en contenedor). Grupo `FarmaciaVitalMed` cargado en RelaX a partir de `grupo.txt`.
Pestaña de RelaX usada: **TRC**. Como la versión probada no acepta `forall`, todo "para todos" se escribe como `not exists ... not exists`.

---

## Ejercicio 1.1. Cinco consultas en cálculo de tuplas

### Consulta 1 — ∃ → `EXISTS`
* **Pregunta del dominio:** ¿Qué personas han sido pacientes en alguna receta emitida?
* **Cálculo de tuplas:**
  ```text
  { p.nombre_pila, p.ap_paterno | persona(p) and exists r (receta(r) and r.id_paciente = p.id_persona) }
  ```
* **SQL equivalente:**
  ```sql
  SELECT p.nombre_pila, p.ap_paterno
  FROM persona p
  WHERE EXISTS (SELECT 1 FROM receta r WHERE r.id_paciente = p.id_persona);
  ```
* **Captura RelaX:** [Consulta 1 en RelaX (PDF)](evidencias/consulta1.pdf)
* **Captura pgAdmin:** ![Consulta 1 SQL](evidencias/c1-sql.png)
* **Resultado en la base (2 filas):** Carlos Mendoza, Laura Gomez.
* **Comprobación:** mismas filas en RelaX y en el gestor ☑

### Consulta 2 — ∀ → `NOT EXISTS` (pregunta con «todos»)
* **Pregunta del dominio:** ¿Qué sucursales tienen en su inventario **todos** los medicamentos que suministra el proveedor 2 (MedSupply Mexico)?
* **Cálculo de tuplas:**
  ```text
  { s.id_sucursal, s.nombre | sucursal(s) and
      not exists su (suministra(su) and su.id_proveedor = 2 and
          not exists a (almacena(a) and a.id_sucursal = s.id_sucursal
                        and a.id_medicamento = su.id_medicamento)) }
  ```
  Se lee: «no existe un medicamento del proveedor 2 que la sucursal no almacene».
* **SQL equivalente:**
  ```sql
  SELECT s.id_sucursal, s.nombre
  FROM sucursal s
  WHERE NOT EXISTS (
      SELECT 1
      FROM suministra su
      WHERE su.id_proveedor = 2
        AND NOT EXISTS (
            SELECT 1 FROM almacena a
            WHERE a.id_sucursal = s.id_sucursal
              AND a.id_medicamento = su.id_medicamento));
  ```
* **Captura RelaX:** [Consulta 2 en RelaX (PDF)](evidencias/consulta2.pdf)
* **Captura pgAdmin:** ![Consulta 2 SQL](evidencias/c2-sql.png)
* **Resultado en la base (1 fila):** 1, VitalMed Centro. El proveedor 2 surte los medicamentos 101 y 103; Centro almacena ambos, Norte solo el 101 y Sur ninguno.
* **Comprobación:** ☑

### Consulta 3 — ∃ con condición entre atributos
* **Pregunta del dominio:** ¿Qué medicamentos están por debajo de su stock mínimo en al menos una sucursal?
* **Cálculo de tuplas:**
  ```text
  { m.id_medicamento, m.nombre | medicamento(m) and
      exists a (almacena(a) and a.id_medicamento = m.id_medicamento
                and a.cantidad < a.stock_minimo) }
  ```
* **SQL equivalente:**
  ```sql
  SELECT m.id_medicamento, m.nombre
  FROM medicamento m
  WHERE EXISTS (SELECT 1 FROM almacena a
                WHERE a.id_medicamento = m.id_medicamento
                  AND a.cantidad < a.stock_minimo);
  ```
* **Captura RelaX:** [Consulta 3 en RelaX (PDF)](evidencias/consulta3.pdf)
* **Captura pgAdmin:** ![Consulta 3 SQL](evidencias/c3-sql.png)
* **Resultado en la base (3 filas):** 101 Paracetamol 500mg (sucursal Norte: 12 < 15), 102 Amoxicilina 500mg (Centro: 8 < 10), 105 Losartan 50mg (Sur: 5 < 8).
* **Comprobación:** ☑

### Consulta 4 — dos ∃ sobre la misma persona (subclases)
* **Pregunta del dominio:** ¿Qué personas son a la vez pacientes y empleados de la farmacia?
* **Cálculo de tuplas:**
  ```text
  { p.nombre_pila, p.ap_paterno | persona(p) and
      exists pa (paciente(pa) and pa.id_persona = p.id_persona) and
      exists e (empleado(e) and e.id_persona = p.id_persona) }
  ```
* **SQL equivalente:**
  ```sql
  SELECT p.nombre_pila, p.ap_paterno
  FROM persona p
  WHERE EXISTS (SELECT 1 FROM paciente pa WHERE pa.id_persona = p.id_persona)
    AND EXISTS (SELECT 1 FROM empleado e  WHERE e.id_persona  = p.id_persona);
  ```
* **Captura RelaX:** [Consulta 4 en RelaX (PDF)](evidencias/consulta4.pdf)
* **Captura pgAdmin:** ![Consulta 4 SQL](evidencias/c4-sql.png)
* **Resultado en la base (1 fila):** David Morales (id 8).
* **Comprobación:** ☑

### Consulta 5 — ¬∃ (ausencia)
* **Pregunta del dominio:** ¿Qué ventas se hicieron sin receta?
* **Cálculo de tuplas:**
  ```text
  { v.id_venta, v.fecha | venta(v) and not exists r (receta(r) and r.id_venta = v.id_venta) }
  ```
* **SQL equivalente:**
  ```sql
  SELECT v.id_venta, v.fecha
  FROM venta v
  WHERE NOT EXISTS (SELECT 1 FROM receta r WHERE r.id_venta = v.id_venta);
  ```
* **Captura RelaX:** [Consulta 5 en RelaX (PDF)](evidencias/consulta5.pdf)
* **Captura pgAdmin:** ![Consulta 5 SQL](evidencias/c5-sql.png)
* **Resultado en la base (2 filas):** venta 501 (2026-11-10 10:15:00) y venta 503 (2026-11-11 16:05:00).
* **Comprobación:** ☑
* **Nota:** una reunión interna `venta JOIN receta` devolvería solo las ventas 502 y 504; las ventas 501 y 503 solo aparecen con una reunión externa o con `NOT EXISTS`.

### Seguridad de las expresiones
Todas las variables están atadas a una relación (`persona(p)`, `receta(r)`, `almacena(a)`...). Ninguna expresión es de la forma `{ t | t.campo = ... }` sin relación, así que todas son seguras y su resultado es finito.

---

## Ejercicio 1.2. Cálculo de dominios

Se reescribe la **Consulta 5** (ventas sin receta). Esquemas: `venta(id_venta, fecha, id_empleado)` y `receta(folio, id_venta, id_doctor, id_paciente, fecha_emision)`.

```text
{ <i, f> | ∃e ( <i, f, e> ∈ venta  ∧  ¬∃fo, d, pa, fe ( <fo, i, d, pa, fe> ∈ receta ) ) }
```

| | Cálculo de tuplas | Cálculo de dominios |
|---|---|---|
| Variables | `v` y `r` (2, cada una es un renglón completo) | `i, f, e, fo, d, pa, fe` (7, una por atributo) |
| Cómo se accede a un atributo | `v.id_venta` | por posición dentro de `<...>` |
| Variables que no importan | no aparecen | `fo, d, pa, fe` hay que nombrarlas aunque no se usen |

**Cuál es más clara:** la de tuplas. Tiene menos variables, no depende del orden de las columnas y se lee casi igual que el `NOT EXISTS` de SQL. En dominios hay que declarar los cuatro atributos de `receta` que no interesan; solo conviene cuando se trabaja con pocos atributos.

---

## Ejercicio 1.3. Una pregunta en tres lenguajes (división)

* **Pregunta del dominio:** ¿Qué proveedores suministran **todos** los medicamentos que se venden con receta?

**Álgebra relacional (RelaX):**
```text
pi proveedor.id_proveedor, proveedor.nombre (
  proveedor join (
    pi id_proveedor (suministra)
    -
    pi id_proveedor (
      (pi id_proveedor (suministra) cross join pi id_medicamento (sigma tipo_venta = 'Receta' (medicamento)))
      -
      pi id_proveedor, id_medicamento (suministra)
    )
  )
)
```
[División en álgebra, RelaX (PDF)](evidencias/div-algebra.pdf)

**Cálculo de tuplas (RelaX, pestaña TRC):**
```text
{ pr.id_proveedor, pr.nombre | proveedor(pr) and
    not exists m (medicamento(m) and m.tipo_venta = 'Receta' and
        not exists s (suministra(s) and s.id_proveedor = pr.id_proveedor
                      and s.id_medicamento = m.id_medicamento)) }
```
[División en TRC, RelaX (PDF)](evidencias/div-trc.pdf)

**SQL:**
```sql
SELECT pr.id_proveedor, pr.nombre
FROM proveedor pr
WHERE NOT EXISTS (
    SELECT 1 FROM medicamento m
    WHERE m.tipo_venta = 'Receta'
      AND NOT EXISTS (
          SELECT 1 FROM suministra s
          WHERE s.id_proveedor = pr.id_proveedor
            AND s.id_medicamento = m.id_medicamento));
```
![División en SQL](evidencias/div-sql.png)

* **Resultado en la base (1 fila):** 1, Distribuidora Farmaceutica del Centro. Los medicamentos con receta son 102 y 105. El proveedor 1 surte ambos; el 2 no surte ninguno; el 3 surte el 102 pero no el 105.
* **Comprobación de que las tres devuelven lo mismo:** ☑ álgebra = TRC = SQL

**Qué lenguaje dice cómo y cuáles dicen qué**
* **Álgebra:** dice **cómo**. Es una receta de operadores en orden: armar todas las parejas proveedor-medicamento, restar las que existen, quedarse con los proveedores que no tienen faltantes. El resultado depende de la secuencia.
* **Cálculo de tuplas:** dice **qué** se quiere («no existe un medicamento con receta que el proveedor no surta») sin indicar pasos.
* **SQL:** es en su mayoría declarativo, igual que el cálculo. Aquí la forma `NOT EXISTS` es casi una traducción literal del cálculo, y el gestor decide el plan de ejecución. SQL también permite escribir la misma división de forma más procedural (con `GROUP BY`/`HAVING COUNT`), pero eso ya mezcla estilos.
