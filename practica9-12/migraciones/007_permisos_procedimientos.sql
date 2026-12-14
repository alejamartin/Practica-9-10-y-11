-- ============================================================================
-- MIGRACION 007: PERMISOS POR PROCEDIMIENTO (ejercicio 4.4) - FARMACIA VITALMED
-- Requiere: 005 (procedimientos) y 006 (roles).
-- Cambio respecto de la Practica 4: rol_aplicacion ya NO escribe directo en las
-- tablas; solo puede llamar a los procedimientos que las modifican.
-- ============================================================================

-- 1. Los procedimientos se ejecutan con los permisos de su DUENO (SECURITY DEFINER).
--    Se fija search_path para que nadie pueda desviar los nombres de tabla.
ALTER PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT)
    SECURITY DEFINER SET search_path = public, pg_temp;
ALTER PROCEDURE sp_recibir_orden(INT)
    SECURITY DEFINER SET search_path = public, pg_temp;

-- 2. EXECUTE llega a PUBLIC por omision: se retira y se otorga solo a la aplicacion.
REVOKE EXECUTE ON PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_recibir_orden(INT) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_registrar_venta(INT, INT, INT, VARCHAR, INT, INT, INT) TO rol_aplicacion;
GRANT EXECUTE ON PROCEDURE sp_recibir_orden(INT) TO rol_aplicacion;

-- 3. Se retira la escritura directa (se conserva SELECT).
REVOKE INSERT, UPDATE, DELETE ON venta, detalle_venta, receta, almacena, orden_reposicion
    FROM rol_aplicacion;
