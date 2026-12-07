# Ejercicio 4.3. Procedimientos almacenados — Farmacia VitalMed

Migración: `migraciones/005_procedimientos.sql`. Pruebas: `pruebas/sp1-exitosa.sql`, `sp1-rechazada.sql`, `sp2-exitosa.sql` y `sp2-rechazada.sql`.
Igual que las pruebas de disparadores, cada prueba corre en un bloque `DO` que **deshace sus cambios al final**; los conteos «antes» y «después» salen en la pestaña **Messages** de pgAdmin.

## Cómo garantiza PostgreSQL que «la base quede como estaba»
Un `CALL` se ejecuta dentro de una sola transacción. Si cualquier instrucción del procedimiento falla, o si se lanza `RAISE EXCEPTION`, PostgreSQL deshace **todo** lo que el procedimiento haya escrito hasta ese punto. Por eso los procedimientos no llevan `COMMIT` ni `ROLLBACK`: validan primero y, si algo falla durante la escritura, el gestor revierte solo.

---

## Procedimiento 1 — `sp_registrar_venta`
* **Operación del dominio:** vender un medicamento en la sucursal del empleado que atiende. Es lo que hace un cajero en cada ticket.
* **Firma:** `CALL sp_registrar_venta(p_id_empleado, p_id_medicamento, p_cantidad, p_folio, p_id_doctor, p_id_paciente, p_id_venta)`. El último es un parámetro `INOUT` que devuelve el id de la venta creada (se pasa `NULL`). Para medicamentos de venta libre, folio, doctor y paciente van en `NULL`.
* **Tablas que toca:** `venta`, `detalle_venta` y `receta` (solo si el medicamento es de receta), y `almacena` de forma indirecta: el disparador `trg_detalle_stock` descuenta las piezas al insertar el detalle. El disparador `trg_detalle_no_caducado` también participa y rechaza medicamentos vencidos.
* **Validaciones (antes de escribir nada):**

| Validación | Mensaje cuando falla |
|---|---|
| cantidad mayor que cero | `La cantidad debe ser mayor que cero (se recibio N)` |
| el empleado existe | `El empleado N no existe` |
| el medicamento existe | `El medicamento N no existe` |
| la sucursal del empleado almacena el medicamento | `La sucursal N no almacena el medicamento M` |
| hay existencias suficientes | `Existencias insuficientes en la sucursal 1: hay 45 pieza(s) del medicamento 101 y se pidieron 50` |
| si es de receta: folio, doctor y paciente presentes | `El medicamento 102 se vende con receta: indique folio, doctor y paciente` |
| si es de receta: el doctor y el paciente existen | `El doctor N no existe` / `El paciente N no existe` |
| (durante la escritura) el folio no se repite | `El folio de receta X ya existe` |

* **Detalles de diseño:** el precio de la línea se toma de `medicamento.costo`; el id de la venta es el máximo más uno, con un candado de transacción (`pg_advisory_xact_lock`) para que dos cajeros simultáneos no obtengan el mismo número; la existencia se bloquea con `FOR UPDATE` mientras se valida.

### Llamadas exitosas (`pruebas/sp1-exitosa.sql`)
Dos llamadas: 3 piezas de Paracetamol (sin receta) y 1 pieza de Amoxicilina con receta `REC-9100`.
```text
ANTES:             ventas=4 detalles=6 recetas=2 stock(1,101)=45 stock(1,102)=8
Venta libre creada con id=505
DESPUES (libre):   ventas=5 detalles=7 recetas=2 stock(1,101)=42 stock(1,102)=8
Venta con receta creada con id=506
DESPUES (receta):  ventas=6 detalles=8 recetas=3 stock(1,101)=42 stock(1,102)=7
OK 4.3-A: ...
```
Captura: ![sp1 exitosa](evidencias/sp1-exitosa.png)

### Llamadas rechazadas (`pruebas/sp1-rechazada.sql`)
```text
ANTES:     ventas=4 detalles=6 recetas=2 stock(1,101)=45 stock(1,102)=8
Rechazo 1: Existencias insuficientes en la sucursal 1: hay 45 pieza(s) del medicamento 101 y se pidieron 50
DESPUES 1: ventas=4 detalles=6 recetas=2 stock(1,101)=45 stock(1,102)=8
Rechazo 2: El medicamento 102 se vende con receta: indique folio, doctor y paciente
DESPUES 2: ventas=4 detalles=6 recetas=2 stock(1,101)=45 stock(1,102)=8
Rechazo 3: El folio de receta REC-9001 ya existe
DESPUES 3: ventas=4 detalles=6 recetas=2 stock(1,101)=45 stock(1,102)=8
OK 4.3-B: ...
```
El rechazo 3 es el que demuestra la reversión: el procedimiento ya había insertado la venta y el detalle (y el disparador ya había descontado una pieza de Amoxicilina) cuando falló el folio repetido. Aun así los conteos de «después» son idénticos a los de «antes».
Captura: ![sp1 rechazada](evidencias/sp1-rechazada.png)

---

## Procedimiento 2 — `sp_recibir_orden`
* **Operación del dominio:** cuando llega el pedido que el proveedor envió, se marca la orden de reposición como `Recibida` y las piezas se suman al inventario de la sucursal.
* **Firma:** `CALL sp_recibir_orden(p_id_orden)`.
* **Tablas que toca:** `orden_reposicion` (estado) y `almacena` (cantidad).
* **Validaciones:** la orden existe (`La orden de reposicion N no existe`) y su estado es `Enviada` (`La orden 701 esta en estado Pendiente; solo se pueden recibir ordenes Enviadas`). La orden se bloquea con `FOR UPDATE`, de modo que dos llamadas simultáneas no pueden sumar las piezas dos veces.

### Llamada exitosa (`pruebas/sp2-exitosa.sql`)
```text
ANTES:   orden701=Pendiente orden702=Enviada stock(2,101)=12
DESPUES: orden701=Pendiente orden702=Recibida stock(2,101)=62
OK 4.3-C: ...
```
Captura: ![sp2 exitosa](evidencias/sp2-exitosa.png)

### Llamadas rechazadas (`pruebas/sp2-rechazada.sql`)
```text
ANTES:     orden701=Pendiente orden702=Enviada stock(2,101)=12
Rechazo 1: La orden 701 esta en estado Pendiente; solo se pueden recibir ordenes Enviadas
Rechazo 2: La orden de reposicion 999 no existe
DESPUES de los rechazos 1 y 2: orden701=Pendiente orden702=Enviada stock(2,101)=12
Rechazo 3: La orden 702 esta en estado Recibida; solo se pueden recibir ordenes Enviadas
DESPUES de recibir 702 y reintentar: orden701=Pendiente orden702=Recibida stock(2,101)=62
OK 4.3-D: ...
```
En el rechazo 3 la orden 702 se recibe una vez (el stock pasa de 12 a 62) y el segundo intento se rechaza: el stock no vuelve a subir.
Captura: ![sp2 rechazada](evidencias/sp2-rechazada.png)

---

## Portabilidad: qué habría que reescribir en MySQL o MariaDB
El lenguaje de los procedimientos casi no es portable. Si el equipo usa un segundo gestor, estos cambios serían necesarios:

| En PostgreSQL (PL/pgSQL) | En MySQL / MariaDB |
|---|---|
| `LANGUAGE plpgsql AS $$ ... $$` | `DELIMITER //` y `CREATE PROCEDURE ... BEGIN ... END //` |
| `RAISE EXCEPTION 'mensaje %', x` | `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = CONCAT('mensaje ', x)` |
| `IF NOT FOUND` tras un `SELECT INTO` | `DECLARE CONTINUE HANDLER FOR NOT FOUND` o contar filas con `SELECT COUNT(*) INTO` |
| `orden_reposicion%ROWTYPE` | no existe; hay que declarar una variable por columna |
| `pg_advisory_xact_lock(9001)` | `GET_LOCK('venta', 10)` (y liberarlo con `RELEASE_LOCK`) |
| `EXCEPTION WHEN unique_violation THEN` | `DECLARE EXIT HANDLER FOR 1062` |
| la reversión es automática si hay error | hay que escribir `START TRANSACTION` y un `DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END` |

El último punto es el de mayor riesgo: en MySQL un procedimiento no es atómico por sí solo; sin la transacción explícita y el manejador, una falla a la mitad dejaría la venta escrita sin su detalle. Además, el disparador de stock (`trg_detalle_stock`) y el de caducidad tendrían que reescribirse con la sintaxis de disparadores de MySQL.
