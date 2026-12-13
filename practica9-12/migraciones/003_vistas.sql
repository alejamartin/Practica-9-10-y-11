-- ============================================================================
-- MIGRACION 003: VISTAS - FARMACIA VITALMED (ejercicio 2.2)
-- Requiere: 001 (esquema). Se ejecuta antes de 004 (disparadores) y 005 (procedimientos).
--   1. v_reporte_ventas   : reporte, oculta una reunion de 6 tablas.
--   2. v_empleado_publico : seguridad, omite la contrasena y el telefono.
--   3. v_medicamento_libre: vista simple que SI admite UPDATE (con WITH CHECK OPTION).
-- ============================================================================

DROP VIEW IF EXISTS v_medicamento_libre;
DROP VIEW IF EXISTS v_empleado_publico;
DROP VIEW IF EXISTS v_reporte_ventas;

-- 1. Vista de REPORTE: una linea por medicamento vendido, con sucursal, empleado e importe.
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

-- 2. Vista de SEGURIDAD: expone al personal sin la contrasena ni el telefono.
CREATE VIEW v_empleado_publico AS
SELECT e.id_persona,
       p.nombre_pila,
       p.ap_paterno,
       e.id_sucursal,
       e.puesto,
       e.fecha_contratacion
FROM empleado e
JOIN persona  p ON p.id_persona = e.id_persona;

-- 3. Vista que intenta admitir UPDATE: una sola tabla, sin agrupar, con filtro.
--    WITH CHECK OPTION impide que un UPDATE saque un renglon del filtro (tipo_venta = 'Libre').
CREATE VIEW v_medicamento_libre AS
SELECT id_medicamento,
       nombre,
       marca,
       tipo_venta,
       costo
FROM medicamento
WHERE tipo_venta = 'Libre'
WITH CHECK OPTION;
