-- ============================================================================
-- Ejercicio 3.3 - Rendimiento (PostgreSQL 16). Dominio: ventas de la farmacia VitalMed.
-- Tabla de 300000 renglones de detalle de venta, una consulta con filtro y un indice.
-- Ejecutar en una base vacia:  psql -U postgres -d rendimiento_vitalmed -f rendimiento.sql
-- ============================================================================
\set ON_ERROR_STOP on
\timing on
-- Sin paralelismo para que el plan antes y despues sea comparable y repetible
SET max_parallel_workers_per_gather = 0;

\echo '=== 0. Carga: 300000 renglones ==='
DROP TABLE IF EXISTS detalle_venta_masivo;
CREATE TABLE detalle_venta_masivo (
    id_venta        INT,
    no_linea        INT,
    id_medicamento  INT,
    id_sucursal     INT,
    fecha           DATE,
    cantidad        INT,
    precio_unitario NUMERIC(8,2)
);
INSERT INTO detalle_venta_masivo
SELECT g, 1, 1 + (g::bigint * 7919) % 2000, 1 + g % 3,
       DATE '2024-01-01' + g % 730, 1 + g % 5, 10 + g % 90
FROM generate_series(1, 300000) AS g;
ANALYZE detalle_venta_masivo;
SELECT COUNT(*) AS renglones, COUNT(*) FILTER (WHERE id_medicamento = 777) AS con_medicamento_777
FROM detalle_venta_masivo;

\echo '=== 1. EXPLAIN ANALYZE ANTES del indice ==='
EXPLAIN ANALYZE
SELECT * FROM detalle_venta_masivo WHERE id_medicamento = 777;

\echo '=== 5a. Costo: INSERT masivo de 100000 renglones SIN indice (se deshace) ==='
BEGIN;
INSERT INTO detalle_venta_masivo
SELECT g, 1, 1 + (g::bigint * 7919) % 2000, 1 + g % 3,
       DATE '2024-01-01' + g % 730, 1 + g % 5, 10 + g % 90
FROM generate_series(300001, 400000) AS g;
ROLLBACK;
VACUUM ANALYZE detalle_venta_masivo;

\echo '=== 2. CREATE INDEX y ANALYZE ==='
CREATE INDEX idx_dvm_medicamento ON detalle_venta_masivo (id_medicamento);
ANALYZE detalle_venta_masivo;

\echo '=== 2. EXPLAIN ANALYZE DESPUES del indice (misma consulta) ==='
EXPLAIN ANALYZE
SELECT * FROM detalle_venta_masivo WHERE id_medicamento = 777;

\echo '=== 4. Consulta que NO aprovecha el indice (operacion sobre la columna) ==='
EXPLAIN ANALYZE
SELECT * FROM detalle_venta_masivo WHERE id_medicamento + 1 = 778;

\echo '=== 5b. Costo: INSERT masivo de 100000 renglones CON indice (se deshace) ==='
BEGIN;
INSERT INTO detalle_venta_masivo
SELECT g, 1, 1 + (g::bigint * 7919) % 2000, 1 + g % 3,
       DATE '2024-01-01' + g % 730, 1 + g % 5, 10 + g % 90
FROM generate_series(300001, 400000) AS g;
ROLLBACK;
VACUUM ANALYZE detalle_venta_masivo;

\echo '=== 5c. Costo: espacio ==='
SELECT pg_size_pretty(pg_relation_size('detalle_venta_masivo')) AS tabla,
       pg_size_pretty(pg_relation_size('idx_dvm_medicamento')) AS indice;
\echo '=============== FIN rendimiento ==============='
