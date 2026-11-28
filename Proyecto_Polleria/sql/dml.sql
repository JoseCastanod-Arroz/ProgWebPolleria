-- ============================================================================
--  dml.sql  -  Datos de prueba (10 registros por tabla) para la base "progweb"
--  Proyecto_Polleria  (PostgreSQL)
--
--  Requiere el esquema ya creado (ver ddl.sql).
--  Respeta el orden de dependencias (FK) y el trigger tr_antes_insertar_pedido
--  (que asigna automaticamente pedido.precio desde el plato; por eso NO se
--  inserta la columna precio en pedido).
--
--  Uso:
--    psql -h localhost -U postgres -d progweb -f sql/ddl.sql     (una vez)
--    psql -h localhost -U postgres -d progweb -f sql/dml.sql
--
--  Idempotente: usa ON CONFLICT DO NOTHING en todas las tablas con PK fija.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- CATALOGOS
-- ----------------------------------------------------------------------------
INSERT INTO rol (id, nombre) VALUES
    (1, 'Mesero'),
    (2, 'Domiciliario'),
    (3, 'Cocinero')
ON CONFLICT (id) DO NOTHING;

INSERT INTO metodo_pago (id, metodo) VALUES
    (1, 'Efectivo'),
    (2, 'Tarjeta débito'),
    (3, 'Tarjeta crédito'),
    (4, 'Transferencia')
ON CONFLICT (id) DO NOTHING;

INSERT INTO tipo_servicio (id, tipo) VALUES
    (1, 'Consumo en el local'),
    (2, 'Para llevar'),
    (3, 'Domicilio')
ON CONFLICT (id) DO NOTHING;

INSERT INTO tipo_movimiento (id, descripcion) VALUES
    (1, 'Ingreso'),
    (2, 'Salida')
ON CONFLICT (id) DO NOTHING;

INSERT INTO proceso (id, descripcion) VALUES
    (1, 'En preparación'),
    (2, 'Entregado'),
    (3, 'En cola'),
    (4, 'Cancelado')
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- CLIENTE (10)
-- ----------------------------------------------------------------------------
INSERT INTO cliente (cc, nombre, telefono, direccion) VALUES
    ('1001', 'Ana Gómez',        '3001112201', 'Calle 1 # 2-10'),
    ('1002', 'Luis Martínez',    '3001112202', 'Calle 2 # 3-11'),
    ('1003', 'Carla Rodríguez',  '3001112203', 'Calle 3 # 4-12'),
    ('1004', 'Pedro Sánchez',    '3001112204', 'Calle 4 # 5-13'),
    ('1005', 'María López',      '3001112205', 'Calle 5 # 6-14'),
    ('1006', 'Jorge Ramírez',    '3001112206', 'Calle 6 # 7-15'),
    ('1007', 'Sofía Torres',     '3001112207', 'Calle 7 # 8-16'),
    ('1008', 'Diego Herrera',    '3001112208', 'Calle 8 # 9-17'),
    ('1009', 'Laura Castro',     '3001112209', 'Calle 9 # 10-18'),
    ('1010', 'Andrés Vargas',    '3001112210', 'Calle 10 # 11-19')
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- PROVEEDOR (10)
-- ----------------------------------------------------------------------------
INSERT INTO proveedor (nit, nombre, direccion, telefono) VALUES
    ('900001', 'Avícola El Corral S.A.S.',   'Carrera 1 # 2-20', '6041112201'),
    ('900002', 'Distribuidora La Granja',    'Carrera 2 # 3-21', '6041112202'),
    ('900003', 'Alimentos del Valle',        'Carrera 3 # 4-22', '6041112203'),
    ('900004', 'Carnes Frescas Ltda.',       'Carrera 4 # 5-23', '6041112204'),
    ('900005', 'Verduras y Más',             'Carrera 5 # 6-24', '6041112205'),
    ('900006', 'Lácteos del Norte',          'Carrera 6 # 7-25', '6041112206'),
    ('900007', 'Abarrotes Central',          'Carrera 7 # 8-26', '6041112207'),
    ('900008', 'Condimentos Premium',        'Carrera 8 # 9-27', '6041112208'),
    ('900009', 'Aceites Industriales',       'Carrera 9 # 10-28','6041112209'),
    ('900010', 'Empaques y Desechables',     'Carrera 10 # 11-29','6041112210')
ON CONFLICT (nit) DO NOTHING;

-- ----------------------------------------------------------------------------
-- INGREDIENTE (10)  -  id explicito (no autoincremental)
-- ----------------------------------------------------------------------------
INSERT INTO ingrediente (id, nombre, descripcion, unidad_medida) VALUES
    (1,  'Pollo',        'Pollo entero fresco',     'kg'),
    (2,  'Papa',         'Papa criolla',            'kg'),
    (3,  'Arroz',        'Arroz blanco',            'kg'),
    (4,  'Aceite',       'Aceite vegetal',          'litro'),
    (5,  'Sal',          'Sal refinada',            'kg'),
    (6,  'Yuca',         'Yuca fresca',             'kg'),
    (7,  'Plátano',      'Plátano verde',           'unidad'),
    (8,  'Gaseosa',      'Gaseosa 1.5 L',           'unidad'),
    (9,  'Ensalada',     'Mezcla de verduras',      'kg'),
    (10, 'Salsa',        'Salsa de la casa',        'litro')
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- PLATO (10)  -  id explicito
-- ----------------------------------------------------------------------------
INSERT INTO plato (id, nombre, precio, descripcion) VALUES
    (1,  'Pollo Broaster 1/4',   15000, 'Cuarto de pollo apanado'),
    (2,  'Pollo Broaster 1/2',   28000, 'Medio pollo apanado'),
    (3,  'Pollo Broaster entero',52000, 'Pollo entero apanado'),
    (4,  'Pollo Asado 1/4',      14000, 'Cuarto de pollo asado'),
    (5,  'Pollo Asado 1/2',      26000, 'Medio pollo asado'),
    (6,  'Pollo Asado entero',   48000, 'Pollo entero asado'),
    (7,  'Combo Personal',       18000, 'Pollo, papa y gaseosa'),
    (8,  'Combo Familiar',       60000, 'Pollo entero, papas y bebida'),
    (9,  'Porción de Papa',       8000, 'Papa a la francesa'),
    (10, 'Gaseosa 1.5 L',         7000, 'Bebida para compartir')
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- MESA (10)  -  id explicito
-- ----------------------------------------------------------------------------
INSERT INTO mesa (id, nro_sillas) VALUES
    (1, 4), (2, 4), (3, 2), (4, 6), (5, 4),
    (6, 8), (7, 2), (8, 4), (9, 6), (10, 4)
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- COCINERO (10)  -  rol 3 (empleados de cocina)
-- ----------------------------------------------------------------------------
INSERT INTO cocinero (cc, nombre, telefono, direccion, salario) VALUES
    ('2001', 'Rosa Jiménez',    '3102223301', 'Diagonal 1 # 2-30', 1500000),
    ('2002', 'Mario Peña',      '3102223302', 'Diagonal 2 # 3-31', 1520000),
    ('2003', 'Elena Díaz',      '3102223303', 'Diagonal 3 # 4-32', 1480000),
    ('2004', 'Oscar Mejía',     '3102223304', 'Diagonal 4 # 5-33', 1550000),
    ('2005', 'Patricia Rojas',  '3102223305', 'Diagonal 5 # 6-34', 1500000),
    ('2006', 'Hernán Ortiz',    '3102223306', 'Diagonal 6 # 7-35', 1600000),
    ('2007', 'Lucía Moreno',    '3102223307', 'Diagonal 7 # 8-36', 1450000),
    ('2008', 'Raúl Guerrero',   '3102223308', 'Diagonal 8 # 9-37', 1530000),
    ('2009', 'Beatriz Niño',    '3102223309', 'Diagonal 9 # 10-38',1510000),
    ('2010', 'Julio Acosta',    '3102223310', 'Diagonal 10 # 11-39',1490000)
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- AGENTE_SERVICIO (10)  -  meseros (rol 1) y domiciliarios (rol 2)
-- ----------------------------------------------------------------------------
INSERT INTO agente_servicio (cc, nombre, telefono, direccion, salario, id_rol) VALUES
    ('3001', 'Camilo Ríos',     '3203334401', 'Transversal 1 # 2-40', 1300000, 1),
    ('3002', 'Daniela Pardo',   '3203334402', 'Transversal 2 # 3-41', 1300000, 1),
    ('3003', 'Felipe Suárez',   '3203334403', 'Transversal 3 # 4-42', 1300000, 1),
    ('3004', 'Natalia Cano',    '3203334404', 'Transversal 4 # 5-43', 1300000, 1),
    ('3005', 'Esteban Lara',    '3203334405', 'Transversal 5 # 6-44', 1300000, 1),
    ('3006', 'Valeria Gil',     '3203334406', 'Transversal 6 # 7-45', 1250000, 2),
    ('3007', 'Tomás Reyes',     '3203334407', 'Transversal 7 # 8-46', 1250000, 2),
    ('3008', 'Carolina Soto',   '3203334408', 'Transversal 8 # 9-47', 1250000, 2),
    ('3009', 'Iván Mesa',       '3203334409', 'Transversal 9 # 10-48',1250000, 2),
    ('3010', 'Paula Franco',    '3203334410', 'Transversal 10 # 11-49',1250000, 2)
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- COMPRA (10)  -  id autoincremental; FK a metodo_pago y proveedor
-- ----------------------------------------------------------------------------
INSERT INTO compra (descripcion, id_metodo_pago, id_proveedor) VALUES
    ('Compra de pollo semana 1',    1, '900001'),
    ('Compra de papa semana 1',     1, '900002'),
    ('Compra de arroz semana 1',    2, '900003'),
    ('Compra de carnes semana 2',   3, '900004'),
    ('Compra de verduras semana 2', 1, '900005'),
    ('Compra de lácteos semana 2',  4, '900006'),
    ('Compra de abarrotes semana 3',2, '900007'),
    ('Compra de condimentos',       1, '900008'),
    ('Compra de aceite semana 3',   3, '900009'),
    ('Compra de empaques',          4, '900010');

-- ----------------------------------------------------------------------------
-- MOVIMIENTO_INVENTARIO (10)  -  5 ingresos (ligados a compra) + 5 salidas.
--  Se referencian las 10 compras recien creadas por su descripcion.
-- ----------------------------------------------------------------------------
-- Ingresos (tipo 1)
INSERT INTO movimiento_inventario (fecha, cantidad, precio_unitario, id_tipo_movimiento, id_ingrediente, id_compra)
VALUES
    (CURRENT_DATE - 20, 50, 9000,  1, 1, (SELECT id FROM compra WHERE descripcion='Compra de pollo semana 1')),
    (CURRENT_DATE - 19, 40, 2500,  1, 2, (SELECT id FROM compra WHERE descripcion='Compra de papa semana 1')),
    (CURRENT_DATE - 18, 60, 3200,  1, 3, (SELECT id FROM compra WHERE descripcion='Compra de arroz semana 1')),
    (CURRENT_DATE - 15, 30, 5000,  1, 4, (SELECT id FROM compra WHERE descripcion='Compra de aceite semana 3')),
    (CURRENT_DATE - 12, 25, 1500,  1, 5, (SELECT id FROM compra WHERE descripcion='Compra de condimentos'));
-- Salidas (tipo 2, consumo; sin compra)
INSERT INTO movimiento_inventario (fecha, cantidad, precio_unitario, id_tipo_movimiento, id_ingrediente, id_compra)
VALUES
    (CURRENT_DATE - 10, 8,  9000,  2, 1, NULL),
    (CURRENT_DATE - 9,  6,  2500,  2, 2, NULL),
    (CURRENT_DATE - 7,  5,  3200,  2, 3, NULL),
    (CURRENT_DATE - 4,  3,  5000,  2, 4, NULL),
    (CURRENT_DATE - 2,  2,  1500,  2, 5, NULL);

-- ----------------------------------------------------------------------------
-- SERVICIO (10)  -  id autoincremental; 8 cerrados + 2 abiertos.
-- ----------------------------------------------------------------------------
INSERT INTO servicio (hora_ingreso, hora_salida, id_mesa, id_agenteservicio, id_tipo_servicio, id_cliente) VALUES
    (CURRENT_DATE - 20 + TIME '12:00', CURRENT_DATE - 20 + TIME '13:10', 1,  '3001', 1, '1001'),
    (CURRENT_DATE - 18 + TIME '13:30', CURRENT_DATE - 18 + TIME '14:25', 2,  '3002', 1, '1002'),
    (CURRENT_DATE - 15 + TIME '19:00', CURRENT_DATE - 15 + TIME '20:05', 3,  '3003', 1, '1003'),
    (CURRENT_DATE - 12 + TIME '12:45', CURRENT_DATE - 12 + TIME '13:40', 4,  '3004', 2, '1004'),
    (CURRENT_DATE - 10 + TIME '20:10', CURRENT_DATE - 10 + TIME '21:00', 5,  '3005', 1, '1005'),
    (CURRENT_DATE - 7  + TIME '13:15', CURRENT_DATE - 7  + TIME '14:05', 6,  '3001', 1, '1006'),
    (CURRENT_DATE - 5  + TIME '18:40', CURRENT_DATE - 5  + TIME '19:35', 7,  '3002', 3, '1007'),
    (CURRENT_DATE - 3  + TIME '12:20', CURRENT_DATE - 3  + TIME '13:15', 8,  '3003', 1, '1008'),
    (CURRENT_DATE - 1  + TIME '19:30', NULL,                             9,  '3004', 1, '1009'),
    (CURRENT_DATE      + TIME '12:10', NULL,                             10, '3005', 1, '1010');

-- ----------------------------------------------------------------------------
-- PEDIDO (10)  -  id autoincremental.
--  NOTA: la columna precio NO se inserta: el trigger tr_antes_insertar_pedido
--  la asigna automaticamente desde plato.precio. Se usan los primeros 10
--  servicios (id 1..10 si la tabla estaba vacia); aqui se referencian de forma
--  robusta por orden de hora_ingreso.
-- ----------------------------------------------------------------------------
INSERT INTO pedido (novedad, id_proceso, id_cocinero, id_servicio, id_plato)
SELECT v.novedad, v.id_proceso, v.id_cocinero, s.id, v.id_plato
FROM (
    VALUES
        (1,  'Sin novedad',     2, '2001', 1),
        (2,  'Sin sal',         2, '2002', 2),
        (3,  'Extra salsa',     2, '2003', 7),
        (4,  'Para compartir',  2, '2004', 8),
        (5,  'Sin novedad',     2, '2005', 5),
        (6,  'Bien cocido',     2, '2006', 3),
        (7,  'Para llevar',     2, '2007', 7),
        (8,  'Sin novedad',     2, '2008', 4),
        (9,  'En preparación',  1, '2009', 6),
        (10, 'En preparación',  1, '2010', 8)
) AS v(orden, novedad, id_proceso, id_cocinero, id_plato)
JOIN (
    SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn
    FROM servicio
) s ON s.rn = v.orden;

-- ----------------------------------------------------------------------------
-- RECETA (10)  -  relaciona plato + ingrediente.
-- ----------------------------------------------------------------------------
INSERT INTO receta (id, unidad_medida, cantidad, id_plato, id_ingrediente) VALUES
    (1,  'kg',    0.25, 1, 1),
    (2,  'kg',    0.50, 2, 1),
    (3,  'kg',    1.00, 3, 1),
    (4,  'kg',    0.20, 9, 2),
    (5,  'kg',    0.30, 7, 3),
    (6,  'litro', 0.05, 1, 4),
    (7,  'kg',    0.01, 1, 5),
    (8,  'unidad',1.00, 7, 8),
    (9,  'kg',    0.15, 5, 9),
    (10, 'litro', 0.03, 2, 10)
ON CONFLICT (id) DO NOTHING;

COMMIT;

-- ============================================================================
--  Verificacion rapida (opcional):
--    SELECT 'cliente', COUNT(*) FROM cliente
--    UNION ALL SELECT 'proveedor', COUNT(*) FROM proveedor
--    UNION ALL SELECT 'ingrediente', COUNT(*) FROM ingrediente
--    UNION ALL SELECT 'plato', COUNT(*) FROM plato
--    UNION ALL SELECT 'mesa', COUNT(*) FROM mesa
--    UNION ALL SELECT 'cocinero', COUNT(*) FROM cocinero
--    UNION ALL SELECT 'agente_servicio', COUNT(*) FROM agente_servicio
--    UNION ALL SELECT 'compra', COUNT(*) FROM compra
--    UNION ALL SELECT 'movimiento_inventario', COUNT(*) FROM movimiento_inventario
--    UNION ALL SELECT 'servicio', COUNT(*) FROM servicio
--    UNION ALL SELECT 'pedido', COUNT(*) FROM pedido
--    UNION ALL SELECT 'receta', COUNT(*) FROM receta;
-- ============================================================================
