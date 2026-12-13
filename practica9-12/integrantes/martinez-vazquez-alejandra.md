# Trabajo individual - Martinez Vazquez Alejandra

Las tres consultas estan tambien en `martinez-vazquez-alejandra.sql`; el contenedor las ejecuta y muestra
la pregunta y el resultado de cada una. Ninguna repite las 27 consultas del equipo.

> Los resultados marcados como "esperado" son los que debe devolver la base. Compare con su captura
> (`evidencias/ind-alejandra-1.png`, `-2.png` y `-3.png`) antes de entregar.

---

## Consulta 1 - Subconsulta correlacionada

**Pregunta:** ¿Qué medicamentos tienen en una sucursal menos existencias que el promedio de esa misma sucursal?

```sql
SELECT a.id_sucursal, m.nombre AS medicamento, a.cantidad
FROM almacena a
JOIN medicamento m ON m.id_medicamento = a.id_medicamento
WHERE a.cantidad < (SELECT AVG(a2.cantidad)
                    FROM almacena a2
                    WHERE a2.id_sucursal = a.id_sucursal)
ORDER BY a.id_sucursal, m.nombre;
```

**Por qué es correlacionada:** la subconsulta usa `a.id_sucursal`, que viene de la consulta de afuera. Se
recalcula para cada renglón de `almacena`: cada existencia se compara con el promedio de *su* sucursal.

**Álgebra relacional extendida** (con agrupación γ):

```
promedio  ←  γ id_sucursal; AVG(cantidad) → prom  ( almacena )
resultado ←  π id_sucursal, nombre, cantidad
             ( σ cantidad < prom ( (almacena ⋈ medicamento) ⋈ promedio ) )
```

En RelaX (pestaña de álgebra):

```
pi id_sucursal, nombre, cantidad (sigma cantidad < prom ((almacena join medicamento) join (gamma id_sucursal; avg(cantidad)->prom (almacena))))
```

**Resultado esperado (2 renglones):**

| id_sucursal | medicamento | cantidad |
|---|---|---|
| 1 | Amoxicilina 500mg | 8 |
| 2 | Paracetamol 500mg | 12 |

**Por qué:** sucursal 1: existencias 45, 8 y 30, promedio 27.67, solo 8 queda abajo. Sucursal 2: 12 y 25, promedio
18.5, queda abajo 12. Sucursal 3: una sola existencia (5) igual a su promedio, así que no es menor.

**Captura:** ![Consulta 1](../evidencias/ind-alejandra-1.png)

---

## Consulta 2 - Reunión de tres tablas (cálculo relacional de tuplas)

**Pregunta:** ¿Qué pacientes han recibido alguna receta de un doctor de Pediatría?

```sql
SELECT DISTINCT p.id_persona, p.nombre_pila, p.ap_paterno
FROM persona p
JOIN receta r ON r.id_paciente = p.id_persona
JOIN doctor d ON d.id_persona  = r.id_doctor
WHERE d.especialidad = 'Pediatria'
ORDER BY p.id_persona;
```

**Cálculo relacional de tuplas:**

```
{ p.id_persona, p.nombre_pila, p.ap_paterno |
    persona(p) ∧ ∃r ( receta(r) ∧ r.id_paciente = p.id_persona ∧
                      ∃d ( doctor(d) ∧ d.id_persona = r.id_doctor ∧ d.especialidad = 'Pediatria' ) ) }
```

En RelaX (pestaña TRC):

```
{ p.id_persona, p.nombre_pila, p.ap_paterno | persona(p) and exists r (receta(r) and r.id_paciente = p.id_persona and exists d (doctor(d) and d.id_persona = r.id_doctor and d.especialidad = 'Pediatria')) }
```

**Resultado esperado (1 renglón):**

| id_persona | nombre_pila | ap_paterno |
|---|---|---|
| 2 | Laura | Gomez |

**Por qué:** el doctor 5 es el único de Pediatría y emitió la receta REC-9002 a la paciente 2. La receta REC-9001 la
emitió el doctor 4 (Medicina General). El `DISTINCT` evita repetir a una paciente con varias recetas.

**Captura:** ![Consulta 2](../evidencias/ind-alejandra-2.png)

---

## Consulta 3 - Tabla derivada con agrupación

**Pregunta:** ¿Qué medicamentos se venden al público a más del 150% de su mejor precio de compra, y cuál es su margen?

```sql
SELECT m.id_medicamento,
       m.nombre,
       m.costo,
       c.mejor_compra,
       ROUND((m.costo - c.mejor_compra) / c.mejor_compra * 100, 1) AS margen_pct
FROM medicamento m
JOIN (SELECT id_medicamento, MIN(precio_compra) AS mejor_compra
      FROM suministra
      GROUP BY id_medicamento) c ON c.id_medicamento = m.id_medicamento
WHERE m.costo > 1.5 * c.mejor_compra
ORDER BY margen_pct DESC;
```

**Álgebra relacional extendida:**

```
mejor     ←  γ id_medicamento; MIN(precio_compra) → mejor_compra  ( suministra )
resultado ←  π id_medicamento, nombre, costo, mejor_compra
             ( σ costo > 1.5 · mejor_compra ( medicamento ⋈ mejor ) )
```

En RelaX (pestaña de álgebra; si no acepta la multiplicación en la condición, use la proyección sin el filtro y compare a mano):

```
pi id_medicamento, nombre, costo, mejor_compra (sigma costo > mejor_compra * 1.5 (medicamento join (gamma id_medicamento; min(precio_compra)->mejor_compra (suministra))))
```

**Resultado esperado (3 renglones):**

| id_medicamento | nombre | costo | mejor_compra | margen_pct |
|---|---|---|---|---|
| 101 | Paracetamol 500mg | 65.00 | 40.00 | 62.5 |
| 103 | Ibuprofeno 400mg | 92.00 | 60.00 | 53.3 |
| 104 | Loratadina 10mg | 110.00 | 72.00 | 52.8 |

**Por qué:** el mejor precio de compra es el mínimo entre los proveedores de cada medicamento (101: 40.00; 102: 98.00;
103: 60.00; 104: 72.00; 105: 165.00). Amoxicilina (145 contra 98, 48.0%) y Losartán (230 contra 165, 39.4%) no pasan del 50%.

**Captura:** ![Consulta 3](../evidencias/ind-alejandra-3.png)

---

## Explicación de un disparador: `trg_detalle_stock`

> Borrador para adaptar: reescríbalo con sus palabras antes de entregar, porque se le preguntará en clase.

Este disparador mantiene al día las existencias de la sucursal cada vez que cambia una línea de venta
(`detalle_venta`). Se ejecuta **después** (`AFTER`) de un `INSERT`, `UPDATE` o `DELETE`, una vez por renglón.

- Al **vender** (`INSERT`): busca la sucursal del empleado que hizo la venta y le resta a `almacena.cantidad` las piezas vendidas.
- Al **borrar** una línea (`DELETE`): le devuelve las piezas a esa sucursal.
- Al **modificar** una línea (`UPDATE`): primero devuelve lo que decía el renglón anterior y luego descuenta lo del nuevo.
  Por eso corregir solo el precio no cambia las existencias: devuelve 1 y descuenta 1 de lo mismo.
- Si la sucursal no almacena ese medicamento, lanza una excepción y la venta se cancela. Si no alcanzan las piezas,
  la restricción `cantidad >= 0` de `almacena` también la cancela.

Es `AFTER` y no `BEFORE` porque primero conviene que la línea de venta ya sea válida (otros disparadores y restricciones
la revisan) y solo entonces se ajusta el inventario.

Qué muestran las pruebas (`t3-stock-actua` y `t3-stock-no-actua`): el stock del medicamento 103 en la sucursal 1 pasa de 30
a 26 tras vender 4, y vuelve a 30 al borrar la línea; corregir un precio deja el stock del medicamento 101 en 45.
