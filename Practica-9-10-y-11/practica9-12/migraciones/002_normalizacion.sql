-- ============================================================================
-- MIGRACIÓN 002: NORMALIZACIÓN DE TABLA DESNORMALIZADA DEL DOMINIO (EJ. 1.3)
-- Proyecto: Farmacia VitalMed
-- ============================================================================

BEGIN;

DROP TABLE IF EXISTS norm_detalle_venta CASCADE;
DROP TABLE IF EXISTS norm_venta CASCADE;
DROP TABLE IF EXISTS norm_empleado CASCADE;
DROP TABLE IF EXISTS norm_sucursal CASCADE;
DROP TABLE IF EXISTS norm_medicamento CASCADE;
DROP TABLE IF EXISTS legacy_dispensacion_sucursal CASCADE;

CREATE TABLE legacy_dispensacion_sucursal (
    id_venta           INT            NOT NULL,
    no_linea           INT            NOT NULL,
    fecha_venta        TIMESTAMP      NOT NULL,
    id_empleado        INT            NOT NULL,
    nombre_empleado    VARCHAR(180)   NOT NULL,
    puesto_empleado    VARCHAR(50)    NOT NULL,
    id_sucursal        INT            NOT NULL,
    nombre_sucursal    VARCHAR(80)    NOT NULL,
    colonia_sucursal   VARCHAR(80)    NOT NULL,
    id_medicamento     INT            NOT NULL,
    nombre_medicamento VARCHAR(100)   NOT NULL,
    marca_medicamento  VARCHAR(80)    NOT NULL,
    cantidad           INT            NOT NULL,
    precio_unitario    NUMERIC(10,2)  NOT NULL,
    CONSTRAINT pk_legacy_dispensacion PRIMARY KEY (id_venta, no_linea)
);

INSERT INTO legacy_dispensacion_sucursal (
    id_venta, no_linea, fecha_venta,
    id_empleado, nombre_empleado, puesto_empleado,
    id_sucursal, nombre_sucursal, colonia_sucursal,
    id_medicamento, nombre_medicamento, marca_medicamento,
    cantidad, precio_unitario
)
SELECT
    v.id_venta,
    dv.no_linea,
    v.fecha,
    e.id_persona,
    CONCAT_WS(' ', p.nombre_pila, p.ap_paterno, p.ap_materno),
    e.puesto,
    s.id_sucursal,
    s.nombre,
    s.colonia,
    m.id_medicamento,
    m.nombre,
    m.marca,
    dv.cantidad,
    dv.precio_unitario
FROM venta v
JOIN detalle_venta dv ON v.id_venta = dv.id_venta
JOIN empleado e       ON v.id_empleado = e.id_persona
JOIN persona p        ON e.id_persona = p.id_persona
JOIN sucursal s       ON e.id_sucursal = s.id_sucursal
JOIN medicamento m    ON dv.id_medicamento = m.id_medicamento;

CREATE TABLE norm_sucursal (
    id_sucursal      INT          PRIMARY KEY,
    nombre_sucursal  VARCHAR(80)  NOT NULL,
    colonia_sucursal VARCHAR(80)  NOT NULL
);

CREATE TABLE norm_empleado (
    id_empleado      INT           PRIMARY KEY,
    nombre_empleado  VARCHAR(180)  NOT NULL,
    puesto_empleado  VARCHAR(50)   NOT NULL,
    id_sucursal      INT           NOT NULL REFERENCES norm_sucursal (id_sucursal)
);

CREATE TABLE norm_venta (
    id_venta     INT        PRIMARY KEY,
    fecha_venta  TIMESTAMP  NOT NULL,
    id_empleado  INT        NOT NULL REFERENCES norm_empleado (id_empleado)
);

CREATE TABLE norm_medicamento (
    id_medicamento     INT           PRIMARY KEY,
    nombre_medicamento VARCHAR(100)  NOT NULL,
    marca_medicamento  VARCHAR(80)   NOT NULL
);

CREATE TABLE norm_detalle_venta (
    id_venta        INT            NOT NULL REFERENCES norm_venta (id_venta),
    no_linea        INT            NOT NULL,
    id_medicamento  INT            NOT NULL REFERENCES norm_medicamento (id_medicamento),
    cantidad        INT            NOT NULL,
    precio_unitario NUMERIC(10,2)  NOT NULL,
    CONSTRAINT pk_norm_detalle_venta PRIMARY KEY (id_venta, no_linea)
);

INSERT INTO norm_sucursal (id_sucursal, nombre_sucursal, colonia_sucursal)
SELECT DISTINCT id_sucursal, nombre_sucursal, colonia_sucursal
FROM legacy_dispensacion_sucursal;

INSERT INTO norm_empleado (id_empleado, nombre_empleado, puesto_empleado, id_sucursal)
SELECT DISTINCT id_empleado, nombre_empleado, puesto_empleado, id_sucursal
FROM legacy_dispensacion_sucursal;

INSERT INTO norm_venta (id_venta, fecha_venta, id_empleado)
SELECT DISTINCT id_venta, fecha_venta, id_empleado
FROM legacy_dispensacion_sucursal;

INSERT INTO norm_medicamento (id_medicamento, nombre_medicamento, marca_medicamento)
SELECT DISTINCT id_medicamento, nombre_medicamento, marca_medicamento
FROM legacy_dispensacion_sucursal;

INSERT INTO norm_detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario)
SELECT id_venta, no_linea, id_medicamento, cantidad, precio_unitario
FROM legacy_dispensacion_sucursal;

COMMIT;
