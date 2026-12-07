# Parte 4. Disparadores — Farmacia VitalMed

Migración: `migraciones/004_disparadores.sql`. Pruebas: `pruebas/t1-...` a `pruebas/t3-...`.
Cada prueba corre dentro de un bloque `DO` que **deshace sus cambios al final**, así que la base queda igual que antes y los resultados de `consultas.md` no se alteran. Los avisos `OK ...` aparecen en la pestaña **Messages** de pgAdmin; si un disparador falla, la prueba termina con error.

Un disparador oculta la regla a quien lea la aplicación, por eso solo se usan donde una restricción declarativa (`CHECK`, `UNIQUE`, clave foránea) no alcanzaba.

---

## Ejercicio 4.2. Disparadores del proyecto

### Disparador 1 — BEFORE: no vender medicamentos caducados
* **Regla del dominio:** una farmacia no puede vender un medicamento cuya fecha de caducidad es anterior a la fecha de la venta.
* **Por qué no bastaba una restricción declarativa:** un `CHECK` solo ve columnas de su propia fila. Aquí se compara `medicamento.caducidad` con `venta.fecha`, que viven en otras dos tablas; una clave foránea solo comprueba que el medicamento exista.
* **Definición:** función `fn_rechazar_caducado()` y disparador `trg_detalle_no_caducado` (`BEFORE INSERT OR UPDATE OF id_venta, id_medicamento ON detalle_venta`).
* **Por fila o por sentencia:** **por fila** (`FOR EACH ROW`), porque cada línea de venta puede tener un medicamento distinto. Al ser `BEFORE`, la fila se rechaza antes de escribirse.
* **Prueba en que actúa** (`pruebas/t1-caducado-rechaza.sql`): venta del 2026-12-20 con Amoxicilina (caduca 2026-12-15).
  * Esperado: `OK 1B: rechazada con el mensaje: No se puede vender el medicamento 102: caduco el 2026-12-15 y la venta es del 2026-12-20`
  * Captura: ![Prueba 1B](evidencias/t1-rechaza.png)
* **Prueba en que no debe actuar** (`pruebas/t1-caducado-no-actua.sql`): venta del 2026-12-06 con Paracetamol (caduca 2027-08-30).
  * Esperado: `OK 1A: la venta con medicamento vigente fue aceptada`
  * Captura: ![Prueba 1A](evidencias/t1-no-actua.png)
* **Carga masiva (100 000 filas):** el disparador haría 200 000 consultas por llave primaria (una a `medicamento` y otra a `venta` por fila). Cada una es rápida, pero la carga tardaría claramente más que sin el disparador. Si el volumen lo exige, se puede validar con una sola consulta antes de insertar, o desactivarlo durante la carga con `ALTER TABLE detalle_venta DISABLE TRIGGER trg_detalle_no_caducado` y revisar después con una consulta de verificación.

### Disparador 2 — AFTER: auditoría del catálogo
* **Regla del dominio:** todo cambio o baja en el catálogo de medicamentos (por ejemplo, el costo) debe quedar registrado: quién lo hizo, cuándo y con qué valores antes y después.
* **Por qué no bastaba una restricción declarativa:** ninguna restricción puede escribir una bitácora; hace falta ejecutar código cuando ocurre el cambio.
* **Definición:** tabla `auditoria_medicamento`, función `fn_auditar_medicamento()` y dos disparadores: `trg_aud_medicamento_upd` (`AFTER UPDATE`, con `WHEN (OLD.* IS DISTINCT FROM NEW.*)`) y `trg_aud_medicamento_del` (`AFTER DELETE`). Se separan porque la condición `WHEN` no puede mencionar `NEW` en un borrado.
* **Por fila o por sentencia:** **por fila**, porque la bitácora guarda los valores `OLD` y `NEW` de cada medicamento. Es `AFTER` porque solo debe registrarse lo que sí se escribió.
* **Prueba en que actúa** (`pruebas/t2-auditoria-actua.sql`): cambiar el costo del Paracetamol de 65.00 a 70.00.
  * Esperado: `Auditoria: usuario=vitalmed, costo antes=65.00, costo despues=70.00` y `OK 2A: el cambio quedo registrado en auditoria_medicamento`
  * Captura: ![Prueba 2A](evidencias/t2-actua.png)
* **Prueba en que no debe actuar** (`pruebas/t2-auditoria-no-actua.sql`): `UPDATE medicamento SET costo = costo`, que no cambia ningún valor.
  * Esperado: `OK 2B: un UPDATE sin cambios no genera auditoria`
  * Captura: ![Prueba 2B](evidencias/t2-no-actua.png)
* **Carga masiva (100 000 filas):** si una actualización masiva cambia 100 000 medicamentos, se insertan 100 000 renglones en la bitácora (uno por fila), cada uno con dos copias JSON de la fila. La bitácora crece rápido y la operación se vuelve varias veces más lenta. Alternativa: un disparador **por sentencia** con tablas de transición (`REFERENCING OLD TABLE AS ... NEW TABLE AS ...`) que inserte todo en una sola operación.

### Disparador 3 — dato derivado: existencias de cada sucursal
* **Regla del dominio:** cada línea de venta descuenta las piezas de `almacena.cantidad` en la sucursal del empleado que vendió; si la línea se borra o se corrige, las piezas vuelven al inventario. Si la sucursal no almacena ese medicamento, la venta se rechaza.
* **Por qué se guarda en lugar de calcularse:** la cantidad inicial de cada sucursal no se puede reconstruir a partir de las ventas, porque no existe una tabla de entradas ni de compras recibidas. Además, el stock se consulta en cada venta, y recalcularlo recorriendo el historial completo sería costoso.
* **Por qué no bastaba una restricción declarativa:** `CHECK (cantidad >= 0)` sí evita existencias negativas (y rechaza ventas por más de lo que hay), pero nada declarativo actualiza una tabla cuando se inserta en otra.
* **Definición:** función `fn_actualizar_stock()` y disparador `trg_detalle_stock` (`AFTER INSERT OR UPDATE OR DELETE ON detalle_venta`). Cubre las tres operaciones: alta (descuenta), baja (devuelve) y cambio (devuelve lo anterior y descuenta lo nuevo).
* **Por fila o por sentencia:** **por fila**, porque cada línea afecta a un renglón distinto de `almacena`.
* **Prueba en que actúa** (`pruebas/t3-stock-actua.sql`): la sucursal 1 vende 4 piezas de Ibuprofeno (stock 30) y luego se borra la línea.
  * Esperado: `Stock de 103 en sucursal 1: inicial=30, tras la venta=26, tras la baja=30` y `OK 3A: ...`
  * Captura: ![Prueba 3A](evidencias/t3-actua.png)
* **Prueba en que no debe actuar** (`pruebas/t3-stock-no-actua.sql`): corregir solo el precio de la línea 1 de la venta 501.
  * Esperado: `OK 3B: corregir el precio no altera el stock (45)`
  * Captura: ![Prueba 3B](evidencias/t3-no-actua.png)
* **Carga masiva (100 000 filas):** cada fila ejecuta dos consultas y un `UPDATE` sobre `almacena`. Como esas filas son pocas (una por sucursal y medicamento), las 100 000 actualizaciones se concentran en los mismos renglones: se bloquean entre sí si hay varias sesiones y generan muchas versiones muertas de cada fila que luego hay que limpiar. Para cargas masivas conviene un disparador por sentencia que agregue las piezas por medicamento y haga un solo `UPDATE` por renglón de `almacena`.
* **Limitación conocida:** si se borra una venta completa y la baja de sus líneas llega por `ON DELETE CASCADE`, el renglón de `venta` ya no existe cuando se ejecuta el disparador, y las piezas no se devuelven. Las ventas se corrigen borrando primero sus líneas.
