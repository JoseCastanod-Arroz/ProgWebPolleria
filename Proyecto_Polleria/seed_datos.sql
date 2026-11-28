-- ============================================================================
--  seed_datos.sql  -  Datos de prueba para la base "progweb" (PostgreSQL)
--  Proyecto_Polleria
--
--  Genera datos coherentes para que los reportes tengan material:
--    - Catalogos: valores reales (rol, metodo_pago, tipo_servicio,
--      tipo_movimiento, proceso) -> solo se insertan si no existen.
--    - Independientes: cliente(100), proveedor(100), ingrediente(100),
--      plato(100), mesa(30), cocinero(20), agente_servicio(80).
--    - Dependientes: compra(100), movimiento_inventario(~200),
--      servicio(100), pedido(~200) con fechas repartidas en ~6 meses.
--
--  Uso:
--    psql -h localhost -U postgres -d progweb -f seed_datos.sql
--  o pegar el contenido en pgAdmin / DBeaver y ejecutar.
--
--  Idempotente en catalogos (ON CONFLICT). Las tablas con id autoincremental
--  reciben filas nuevas en cada corrida; ejecutar una sola vez para los
--  volumenes indicados.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1) CATALOGOS (valores reales, idempotentes)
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
    (1, 'En mesa'),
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
-- 2) CLIENTE (100)  -  cc como texto
-- ----------------------------------------------------------------------------
INSERT INTO cliente (cc, nombre, telefono, direccion)
SELECT
    (1000000000 + g)::text                                   AS cc,
    'Cliente ' || g                                          AS nombre,
    '3' || LPAD(((g * 37 + 1000000) % 100000000)::text, 9, '0') AS telefono,
    'Calle ' || ((g % 90) + 1) || ' # ' || ((g % 50) + 1) || '-' || ((g * 7 % 80) + 1) AS direccion
FROM generate_series(1, 100) AS g
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 3) PROVEEDOR (100)  -  nit como texto
-- ----------------------------------------------------------------------------
INSERT INTO proveedor (nit, nombre, direccion, telefono)
SELECT
    (900000000 + g)::text                                    AS nit,
    'Proveedor ' || g || ' S.A.S.'                           AS nombre,
    'Carrera ' || ((g % 60) + 1) || ' # ' || ((g % 40) + 1) || '-' || ((g * 3 % 70) + 1) AS direccion,
    '60' || LPAD(((g * 53 + 500000) % 10000000)::text, 7, '0') AS telefono
FROM generate_series(1, 100) AS g
ON CONFLICT (nit) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 4) INGREDIENTE (100)  -  id NO autoincremental: se asigna explicito sin
--    colisionar con los ids ya existentes.
-- ----------------------------------------------------------------------------
INSERT INTO ingrediente (id, nombre, descripcion, unidad_medida)
SELECT
    (SELECT COALESCE(MAX(id), 0) FROM ingrediente) + g       AS id,
    'Ingrediente ' || g,
    'Descripción del ingrediente ' || g,
    (ARRAY['kg', 'g', 'litro', 'ml', 'unidad'])[(g % 5) + 1]
FROM generate_series(1, 100) AS g;

-- ----------------------------------------------------------------------------
-- 5) PLATO (100)  -  id NO autoincremental.
-- ----------------------------------------------------------------------------
INSERT INTO plato (id, nombre, precio, descripcion)
SELECT
    (SELECT COALESCE(MAX(id), 0) FROM plato) + g             AS id,
    'Plato ' || g,
    (8000 + (g % 25) * 1500)::numeric                        AS precio,   -- 8.000 a 44.000
    'Plato típico número ' || g
FROM generate_series(1, 100) AS g;

-- ----------------------------------------------------------------------------
-- 6) MESA (30)  -  id NO autoincremental.
-- ----------------------------------------------------------------------------
INSERT INTO mesa (id, nro_sillas)
SELECT
    (SELECT COALESCE(MAX(id), 0) FROM mesa) + g              AS id,
    (2 + (g % 7))                                            -- entre 2 y 8 sillas
FROM generate_series(1, 30) AS g;

-- ----------------------------------------------------------------------------
-- 7) COCINERO (20)  -  rol 3
-- ----------------------------------------------------------------------------
INSERT INTO cocinero (cc, nombre, telefono, direccion, salario)
SELECT
    (2000000000 + g)::text,
    'Cocinero ' || g,
    '31' || LPAD(((g * 41 + 2000000) % 100000000)::text, 8, '0'),
    'Diagonal ' || ((g % 30) + 1) || ' # ' || ((g % 20) + 1) || '-' || ((g * 5 % 50) + 1),
    (1300000 + (g % 10) * 90000)::numeric                    -- salario escalonado
FROM generate_series(1, 20) AS g
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 8) AGENTE_SERVICIO (80)  -  mezcla de meseros (rol 1) y domiciliarios (rol 2)
-- ----------------------------------------------------------------------------
INSERT INTO agente_servicio (cc, nombre, telefono, direccion, salario, id_rol)
SELECT
    (3000000000 + g)::text,
    CASE WHEN (g % 2) = 0 THEN 'Mesero ' || g ELSE 'Domiciliario ' || g END,
    '32' || LPAD(((g * 29 + 3000000) % 100000000)::text, 8, '0'),
    'Transversal ' || ((g % 40) + 1) || ' # ' || ((g % 25) + 1) || '-' || ((g * 9 % 60) + 1),
    (1160000 + (g % 8) * 70000)::numeric,
    CASE WHEN (g % 2) = 0 THEN 1 ELSE 2 END                  -- par=Mesero, impar=Domiciliario
FROM generate_series(1, 80) AS g
ON CONFLICT (cc) DO NOTHING;

-- ----------------------------------------------------------------------------
-- 9) COMPRA (100)  -  referencia metodo_pago y proveedor existentes
-- ----------------------------------------------------------------------------
INSERT INTO compra (descripcion, id_metodo_pago, id_proveedor)
SELECT
    'Compra de insumos #' || g,
    ((g % 4) + 1)                                            AS id_metodo_pago,
    -- toma un proveedor existente de forma ciclica
    (SELECT nit FROM proveedor ORDER BY nit OFFSET (g % (SELECT COUNT(*) FROM proveedor)) LIMIT 1) AS id_proveedor
FROM generate_series(1, 100) AS g;

-- ----------------------------------------------------------------------------
-- 10) MOVIMIENTO_INVENTARIO (~200)
--     Ingresos (tipo 1) ligados a compras + salidas (tipo 2) sin compra.
--     Fechas repartidas en los ultimos ~180 dias.
-- ----------------------------------------------------------------------------

-- 100 ingresos, cada uno asociado a una compra e ingrediente
INSERT INTO movimiento_inventario (fecha, cantidad, precio_unitario, id_tipo_movimiento, id_ingrediente, id_compra)
SELECT
    NOW() - ((g * 1.7)::int || ' days')::interval            AS fecha,
    (5 + (g % 50))::numeric                                  AS cantidad,
    (1000 + (g % 40) * 250)::numeric                         AS precio_unitario,
    1                                                        AS id_tipo_movimiento,
    (SELECT id FROM ingrediente ORDER BY id OFFSET (g % (SELECT COUNT(*) FROM ingrediente)) LIMIT 1) AS id_ingrediente,
    (SELECT id FROM compra      ORDER BY id OFFSET (g % (SELECT COUNT(*) FROM compra))      LIMIT 1) AS id_compra
FROM generate_series(1, 100) AS g;

-- 100 salidas (consumo), sin compra asociada
INSERT INTO movimiento_inventario (fecha, cantidad, precio_unitario, id_tipo_movimiento, id_ingrediente, id_compra)
SELECT
    NOW() - ((g * 1.3)::int || ' days')::interval            AS fecha,
    (1 + (g % 15))::numeric                                  AS cantidad,
    (1000 + (g % 40) * 250)::numeric                         AS precio_unitario,
    2                                                        AS id_tipo_movimiento,
    (SELECT id FROM ingrediente ORDER BY id OFFSET (g % (SELECT COUNT(*) FROM ingrediente)) LIMIT 1) AS id_ingrediente,
    NULL                                                     AS id_compra
FROM generate_series(1, 100) AS g;

-- ----------------------------------------------------------------------------
-- 11) SERVICIO (100)
--     hora_ingreso repartida en ~180 dias; la mayoria cerrados (hora_salida),
--     unos pocos abiertos (hora_salida NULL) para "Monitoreo".
-- ----------------------------------------------------------------------------
INSERT INTO servicio (hora_ingreso, hora_salida, id_mesa, id_agenteservicio, id_tipo_servicio, id_cliente)
SELECT
    ing                                                      AS hora_ingreso,
    -- 90% cerrados: salida = ingreso + 30..170 min ; 10% abiertos (NULL)
    CASE WHEN (g % 10) = 0 THEN NULL
         ELSE ing + (((g % 15) * 10 + 30) || ' minutes')::interval
    END                                                      AS hora_salida,
    (SELECT id FROM mesa ORDER BY id OFFSET (g % (SELECT COUNT(*) FROM mesa)) LIMIT 1) AS id_mesa,
    -- agente de servicio: solo meseros (rol 1)
    (SELECT cc FROM agente_servicio WHERE id_rol = 1 ORDER BY cc OFFSET (g % (SELECT COUNT(*) FROM agente_servicio WHERE id_rol = 1)) LIMIT 1) AS id_agenteservicio,
    ((g % 3) + 1)                                            AS id_tipo_servicio,
    (SELECT cc FROM cliente ORDER BY cc OFFSET (g % (SELECT COUNT(*) FROM cliente)) LIMIT 1) AS id_cliente
FROM (
    SELECT g, NOW() - ((g * 1.8)::int || ' days')::interval
                  + (((g * 7) % 10) || ' hours')::interval AS ing
    FROM generate_series(1, 100) AS g
) s;

-- ----------------------------------------------------------------------------
-- 12) PEDIDO (~200)  -  1 a 3 pedidos por servicio.
--     precio tomado del plato (coherente con la logica de la app).
-- ----------------------------------------------------------------------------
INSERT INTO pedido (novedad, precio, id_proceso, id_cocinero, id_servicio, id_plato)
SELECT
    CASE WHEN (n % 4) = 0 THEN 'Sin picante'
         WHEN (n % 4) = 1 THEN 'Para compartir'
         WHEN (n % 4) = 2 THEN 'Extra salsa'
         ELSE 'Sin novedad' END                              AS novedad,
    pl.precio                                                AS precio,
    -- servicios cerrados -> entregado(2); abiertos -> en preparacion(1)
    CASE WHEN sv.hora_salida IS NULL THEN 1 ELSE 2 END        AS id_proceso,
    (SELECT cc FROM cocinero ORDER BY cc OFFSET (n % (SELECT COUNT(*) FROM cocinero)) LIMIT 1) AS id_cocinero,
    sv.id                                                    AS id_servicio,
    pl.id                                                    AS id_plato
FROM servicio sv
CROSS JOIN LATERAL (
    -- entre 1 y 3 pedidos por servicio
    SELECT gs AS n FROM generate_series(1, 1 + (sv.id % 3)) AS gs
) r
CROSS JOIN LATERAL (
    -- un plato distinto segun el indice
    SELECT id, precio FROM plato ORDER BY id OFFSET ((sv.id + r.n) % (SELECT COUNT(*) FROM plato)) LIMIT 1
) pl;

COMMIT;

-- ============================================================================
--  Verificacion rapida de conteos (opcional):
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
--    UNION ALL SELECT 'pedido', COUNT(*) FROM pedido;
-- ============================================================================
