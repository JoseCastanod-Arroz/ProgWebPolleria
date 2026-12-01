-- ============================================================================
--  seed.sql  -  Pobla MESAS, MESEROS, PLATOS e INGREDIENTES en la base "progweb"
--  Proyecto_Polleria  (PostgreSQL)
--
--  Requiere el esquema ya creado (ver ddl.sql).
--  Idempotente: usa ON CONFLICT DO NOTHING, se puede ejecutar varias veces.
--
--  NOTA: "mesero" no es una tabla propia; es un agente_servicio con id_rol = 1
--  (el rol 'Mesero'). El seed garantiza ese rol antes de insertar meseros.
--
--  Uso:
--    psql -h localhost -U postgres -d progweb -f sql/seed.sql
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- ROL requerido (Mesero = 1). Necesario para la FK de agente_servicio.id_rol.
-- ----------------------------------------------------------------------------
INSERT INTO rol (id, nombre) VALUES
    (1, 'Mesero')
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- MESAS (10)  -  id explicito, numero de sillas variado.
-- ----------------------------------------------------------------------------
INSERT INTO mesa (id, nro_sillas) VALUES
    (1, 4),
    (2, 4),
    (3, 2),
    (4, 6),
    (5, 4),
    (6, 8),
    (7, 2),
    (8, 4),
    (9, 6),
    (10, 4)
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- MESEROS (10)  -  agente_servicio con id_rol = 1.
-- ----------------------------------------------------------------------------
INSERT INTO agente_servicio (cc, nombre, telefono, direccion, salario, id_rol) VALUES
    ('3001', 'Camilo Ríos',    '3203334401', 'Transversal 1 # 2-40',  1300000, 1),
    ('3002', 'Daniela Pardo',  '3203334402', 'Transversal 2 # 3-41',  1300000, 1),
    ('3003', 'Felipe Suárez',  '3203334403', 'Transversal 3 # 4-42',  1300000, 1),
    ('3004', 'Natalia Cano',   '3203334404', 'Transversal 4 # 5-43',  1300000, 1),
    ('3005', 'Esteban Lara',   '3203334405', 'Transversal 5 # 6-44',  1300000, 1),
    ('3006', 'Valeria Gil',    '3203334406', 'Transversal 6 # 7-45',  1320000, 1),
    ('3007', 'Tomás Reyes',    '3203334407', 'Transversal 7 # 8-46',  1320000, 1),
    ('3008', 'Carolina Soto',  '3203334408', 'Transversal 8 # 9-47',  1320000, 1),
    ('3009', 'Iván Mesa',      '3203334409', 'Transversal 9 # 10-48', 1340000, 1),
    ('3010', 'Paula Franco',   '3203334410', 'Transversal 10 # 11-49',1340000, 1)
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- PLATOS (10)  -  id explicito, precio en pesos.
-- ----------------------------------------------------------------------------
INSERT INTO plato (id, nombre, precio, descripcion) VALUES
    (1,  'Pollo Broaster 1/4',    15000, 'Cuarto de pollo apanado'),
    (2,  'Pollo Broaster 1/2',    28000, 'Medio pollo apanado'),
    (3,  'Pollo Broaster entero', 52000, 'Pollo entero apanado'),
    (4,  'Pollo Asado 1/4',       14000, 'Cuarto de pollo asado'),
    (5,  'Pollo Asado 1/2',       26000, 'Medio pollo asado'),
    (6,  'Pollo Asado entero',    48000, 'Pollo entero asado'),
    (7,  'Combo Personal',        18000, 'Pollo, papa y gaseosa'),
    (8,  'Combo Familiar',        60000, 'Pollo entero, papas y bebida'),
    (9,  'Porción de Papa',        8000, 'Papa a la francesa'),
    (10, 'Gaseosa 1.5 L',          7000, 'Bebida para compartir')
ON CONFLICT (id) DO NOTHING;

-- ----------------------------------------------------------------------------
-- INGREDIENTES (10)  -  id explicito, unidad de medida variada.
-- ----------------------------------------------------------------------------
INSERT INTO ingrediente (id, nombre, descripcion, unidad_medida) VALUES
    (1,  'Pollo',    'Pollo entero fresco', 'kg'),
    (2,  'Papa',     'Papa criolla',        'kg'),
    (3,  'Arroz',    'Arroz blanco',        'kg'),
    (4,  'Aceite',   'Aceite vegetal',      'litro'),
    (5,  'Sal',      'Sal refinada',        'kg'),
    (6,  'Yuca',     'Yuca fresca',         'kg'),
    (7,  'Plátano',  'Plátano verde',       'unidad'),
    (8,  'Gaseosa',  'Gaseosa 1.5 L',       'unidad'),
    (9,  'Ensalada', 'Mezcla de verduras',  'kg'),
    (10, 'Salsa',    'Salsa de la casa',    'litro')
ON CONFLICT (id) DO NOTHING;

COMMIT;

-- ============================================================================
--  Verificacion rapida (opcional):
--    SELECT 'mesa',   COUNT(*) FROM mesa
--    UNION ALL SELECT 'mesero',      COUNT(*) FROM agente_servicio WHERE id_rol = 1
--    UNION ALL SELECT 'plato',       COUNT(*) FROM plato
--    UNION ALL SELECT 'ingrediente', COUNT(*) FROM ingrediente;
-- ============================================================================
