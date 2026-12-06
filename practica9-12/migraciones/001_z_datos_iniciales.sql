-- ============================================================================
-- DATOS INICIALES - FARMACIA VITALMED (mismos datos de grupo.txt)
-- Se ejecuta despues de 001_esquema_base.sql y antes de 002_normalizacion.sql
-- ============================================================================

INSERT INTO persona (id_persona, nombre_pila, ap_paterno, ap_materno, telefono) VALUES
  (1, 'Carlos', 'Mendoza',  'Ruiz',    '5512345601'),
  (2, 'Laura',  'Gomez',    'Silva',   '5512345602'),
  (3, 'Miguel', 'Torres',   'Vega',    '5512345603'),
  (4, 'Ana',    'Ramirez',  'Lopez',   '5512345604'),
  (5, 'Jorge',  'Castillo', 'Diaz',    '5512345605'),
  (6, 'Sofia',  'Herrera',  'Nunez',   '5512345606'),
  (7, 'Elena',  'Rojas',    'Paredes', '5512345607'),
  (8, 'David',  'Morales',  NULL,      '5512345608');

INSERT INTO paciente (id_persona, fecha_nac) VALUES
  (1, '1990-04-12'),
  (2, '1985-11-23'),
  (3, '2001-07-08'),
  (8, '1998-02-19');

INSERT INTO alergia_paciente (id_persona, alergia) VALUES
  (1, 'Penicilina'),
  (1, 'Sulfas'),
  (2, 'AINEs'),
  (8, 'Polen');

INSERT INTO doctor (id_persona, cedula_prof, especialidad) VALUES
  (4, 'CED-1045821', 'Medicina General'),
  (5, 'CED-2098345', 'Pediatria');

INSERT INTO sucursal (id_sucursal, nombre, calle, numero, colonia) VALUES
  (1, 'VitalMed Centro', 'Av. Juarez',           '120',  'Centro'),
  (2, 'VitalMed Norte',  'Calz. Vallejo',        '845',  'Industrial Vallejo'),
  (3, 'VitalMed Sur',    'Av. Insurgentes Sur',  '2310', 'San Angel');

INSERT INTO empleado (id_persona, id_sucursal, contrasena, puesto, fecha_contratacion) VALUES
  (6, 1, 'hash_emp6', 'Farmaceutico', '2024-01-15'),
  (7, 2, 'hash_emp7', 'Cajero',       '2024-06-01'),
  (8, 1, 'hash_emp8', 'Encargado',    '2023-09-10');

INSERT INTO medicamento (id_medicamento, nombre, marca, caducidad, tipo_venta, costo) VALUES
  (101, 'Paracetamol 500mg', 'Tempra',    '2027-08-30', 'Libre',   65.00),
  (102, 'Amoxicilina 500mg', 'Amoxil',    '2026-12-15', 'Receta', 145.00),
  (103, 'Ibuprofeno 400mg',  'Advil',     '2027-05-20', 'Libre',   92.00),
  (104, 'Loratadina 10mg',   'Clarityne', '2027-10-10', 'Libre',  110.00),
  (105, 'Losartan 50mg',     'Cozaar',    '2027-03-01', 'Receta', 230.00);

INSERT INTO sustancia_activa (id_medicamento, sustancia) VALUES
  (101, 'Paracetamol'),
  (102, 'Amoxicilina trihidratada'),
  (103, 'Ibuprofeno'),
  (104, 'Loratadina'),
  (105, 'Losartan potasico');

INSERT INTO proveedor (id_proveedor, nombre) VALUES
  (1, 'Distribuidora Farmaceutica del Centro'),
  (2, 'MedSupply Mexico'),
  (3, 'BioFarma Nacional');

INSERT INTO telefono_proveedor (id_proveedor, telefono) VALUES
  (1, '5550011001'),
  (1, '5550011002'),
  (2, '5550022001'),
  (3, '5550033001');

INSERT INTO suministra (id_proveedor, id_medicamento, precio_compra) VALUES
  (1, 101,  42.00),
  (1, 102,  98.00),
  (1, 105, 165.00),
  (2, 101,  40.00),
  (2, 103,  60.00),
  (3, 102, 102.00),
  (3, 104,  72.00);

INSERT INTO almacena (id_sucursal, id_medicamento, cantidad, stock_minimo) VALUES
  (1, 101, 45, 15),
  (1, 102,  8, 10),
  (1, 103, 30, 10),
  (2, 101, 12, 15),
  (2, 104, 25, 10),
  (3, 105,  5,  8);

INSERT INTO venta (id_venta, fecha, id_empleado) VALUES
  (501, '2026-11-10 10:15:00', 6),
  (502, '2026-11-10 12:40:00', 6),
  (503, '2026-11-11 16:05:00', 7),
  (504, '2026-11-12 18:20:00', 8);

INSERT INTO receta (folio, id_venta, id_doctor, id_paciente, fecha_emision) VALUES
  ('REC-9001', 502, 4, 1, '2026-11-10'),
  ('REC-9002', 504, 5, 2, '2026-11-12');

INSERT INTO detalle_venta (id_venta, no_linea, id_medicamento, cantidad, precio_unitario) VALUES
  (501, 1, 101, 2,  65.00),
  (501, 2, 103, 1,  92.00),
  (502, 1, 102, 1, 145.00),
  (502, 2, 101, 1,  65.00),
  (503, 1, 104, 3, 110.00),
  (504, 1, 105, 1, 230.00);

INSERT INTO orden_reposicion (id_orden, id_sucursal, id_medicamento, id_proveedor, fecha, cantidad_solicitada, estado) VALUES
  (701, 1, 102, 1, '2026-11-13', 30, 'Pendiente'),
  (702, 2, 101, 2, '2026-11-13', 50, 'Enviada'),
  (703, 3, 105, 1, '2026-11-14', 20, 'Pendiente');
