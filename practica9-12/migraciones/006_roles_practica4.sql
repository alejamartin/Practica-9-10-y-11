-- ============================================================================
-- MIGRACION 006: ROLES Y PERMISOS (estado de la Practica 4) - FARMACIA VITALMED
-- Requiere: 003 (vistas) y las tablas del esquema base.
--   rol_consulta  : solo lee vistas (rol de consulta de la Practica 4).
--   rol_aplicacion: la aplicacion; aqui todavia escribe directo en las tablas.
-- Los roles existen en todo el servidor, por eso se crean solo si faltan
-- (el script de la base se puede ejecutar varias veces).
-- ============================================================================

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_consulta') THEN
        CREATE ROLE rol_consulta NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_aplicacion') THEN
        CREATE ROLE rol_aplicacion NOLOGIN;
    END IF;
END $$;

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM rol_consulta, rol_aplicacion;

-- rol_consulta: SELECT solo sobre vistas; ninguna tabla base.
GRANT SELECT ON v_reporte_ventas, v_empleado_publico, v_medicamento_libre, v_venta_total
    TO rol_consulta;

-- rol_aplicacion: lectura de las tablas de operacion y escritura DIRECTA (Practica 4).
GRANT SELECT ON venta, detalle_venta, receta, almacena, orden_reposicion,
                medicamento, sucursal, proveedor
    TO rol_aplicacion;
GRANT INSERT, UPDATE, DELETE ON venta, detalle_venta, receta, almacena, orden_reposicion
    TO rol_aplicacion;
