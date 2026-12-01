-- ============================================================================
--  borrar_dml.sql  -  Elimina EXACTAMENTE los datos insertados por sql/dml.sql
--  Base "progweb" (PostgreSQL) - Proyecto_Polleria
--
--  Borra en orden inverso de dependencias (FK). Identifica los registros por
--  los mismos valores que inserto el dml:
--    - PK fijas (cliente.cc 1001..1010, proveedor.nit 900001..900010,
--      ingrediente/plato/mesa/receta/catalogos con id fijo, cc de empleados).
--    - Tablas con id autoincremental (compra, movimiento_inventario, servicio,
--      pedido): se identifican por sus valores caracteristicos (descripciones,
--      FKs a datos de prueba), no por un id fijo.
--
--  Por defecto NO borra los catalogos (rol, metodo_pago, tipo_servicio,
--  tipo_movimiento, proceso) porque suelen ser datos base reutilizables.
--  Si quieres borrarlos tambien, descomenta la seccion "CATALOGOS" al final.
--
--  Uso:
--    psql -h localhost -U postgres -d progweb -f sql/borrar_dml.sql
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1) PEDIDO  (depende de servicio, cocinero, plato, proceso)
--    El dml creo pedidos con los cocineros 2001..2010 de prueba.
-- ----------------------------------------------------------------------------
DELETE FROM pedido
WHERE id_cocinero BETWEEN '2001' AND '2010'
   OR id_servicio IN (
          SELECT id FROM servicio
          WHERE id_cliente BETWEEN '1001' AND '1010'
       );

-- ----------------------------------------------------------------------------
-- 2) SERVICIO  (depende de mesa, agente_servicio, tipo_servicio, cliente)
--    Identificado por los clientes / agentes de prueba.
-- ----------------------------------------------------------------------------
DELETE FROM servicio
WHERE id_cliente BETWEEN '1001' AND '1010'
   OR id_agenteservicio BETWEEN '3001' AND '3010';

-- ----------------------------------------------------------------------------
-- 3) MOVIMIENTO_INVENTARIO  (depende de ingrediente, tipo_movimiento, compra)
--    Los ingresos referencian las compras de prueba; las salidas usan los
--    ingredientes 1..5. Se borran ambos conjuntos.
-- ----------------------------------------------------------------------------
DELETE FROM movimiento_inventario
WHERE id_compra IN (
          SELECT id FROM compra
          WHERE id_proveedor BETWEEN '900001' AND '900010'
       )
   OR (id_compra IS NULL AND id_ingrediente BETWEEN 1 AND 5);

-- ----------------------------------------------------------------------------
-- 4) COMPRA  (depende de metodo_pago, proveedor)
--    Identificada por los proveedores de prueba 900001..900010.
-- ----------------------------------------------------------------------------
DELETE FROM compra
WHERE id_proveedor BETWEEN '900001' AND '900010';

-- ----------------------------------------------------------------------------
-- 5) RECETA  (depende de plato, ingrediente)  -  ids fijos 1..10
-- ----------------------------------------------------------------------------
DELETE FROM receta WHERE id BETWEEN 1 AND 10;

-- ----------------------------------------------------------------------------
-- 6) Entidades base de prueba (ya sin referencias)
-- ----------------------------------------------------------------------------
DELETE FROM agente_servicio WHERE cc  BETWEEN '3001' AND '3010';
DELETE FROM cocinero        WHERE cc  BETWEEN '2001' AND '2010';
DELETE FROM cliente         WHERE cc  BETWEEN '1001' AND '1010';
DELETE FROM proveedor       WHERE nit BETWEEN '900001' AND '900010';
DELETE FROM mesa            WHERE id  BETWEEN 1 AND 10;
DELETE FROM plato           WHERE id  BETWEEN 1 AND 10;
DELETE FROM ingrediente     WHERE id  BETWEEN 1 AND 10;

-- ----------------------------------------------------------------------------
-- 7) CATALOGOS  (opcional)  -  normalmente se conservan.
--    Descomenta si tambien quieres eliminar los catalogos que inserto el dml.
-- ----------------------------------------------------------------------------
-- DELETE FROM proceso        WHERE id BETWEEN 1 AND 4;
-- DELETE FROM tipo_movimiento WHERE id BETWEEN 1 AND 2;
-- DELETE FROM tipo_servicio  WHERE id BETWEEN 1 AND 3;
-- DELETE FROM metodo_pago    WHERE id BETWEEN 1 AND 4;
-- DELETE FROM rol            WHERE id BETWEEN 1 AND 3;

COMMIT;

-- ============================================================================
--  Verificacion rapida (debe dar 0 en todas tras el borrado):
--    SELECT 'cliente',   COUNT(*) FROM cliente   WHERE cc  BETWEEN '1001' AND '1010'
--    UNION ALL SELECT 'proveedor', COUNT(*) FROM proveedor WHERE nit BETWEEN '900001' AND '900010'
--    UNION ALL SELECT 'cocinero',  COUNT(*) FROM cocinero  WHERE cc  BETWEEN '2001' AND '2010'
--    UNION ALL SELECT 'agente',    COUNT(*) FROM agente_servicio WHERE cc BETWEEN '3001' AND '3010'
--    UNION ALL SELECT 'plato',     COUNT(*) FROM plato     WHERE id  BETWEEN 1 AND 10
--    UNION ALL SELECT 'ingrediente',COUNT(*) FROM ingrediente WHERE id BETWEEN 1 AND 10
--    UNION ALL SELECT 'mesa',      COUNT(*) FROM mesa      WHERE id  BETWEEN 1 AND 10
--    UNION ALL SELECT 'receta',    COUNT(*) FROM receta    WHERE id  BETWEEN 1 AND 10
--    UNION ALL SELECT 'compra',    COUNT(*) FROM compra    WHERE id_proveedor BETWEEN '900001' AND '900010';
-- ============================================================================
