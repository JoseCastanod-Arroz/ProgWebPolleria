-- ============================================================================
--  borrar_datos_prueba.sql  -  Elimina SOLO los datos generados por seed_datos.sql
--  Base "progweb" (PostgreSQL) - Proyecto_Polleria
--
--  Opcion A (borrado selectivo): preserva tus datos previos y los catalogos
--  (rol, metodo_pago, tipo_servicio, tipo_movimiento, proceso).
--
--  Patrones de prueba:
--    cliente.cc          1000000001 .. 1000000100
--    proveedor.nit        900000001 ..  900000100
--    cocinero.cc         2000000001 .. 2000000020
--    agente_servicio.cc  3000000001 .. 3000000080
--    ingrediente.nombre  'Ingrediente %'
--    plato.nombre        'Plato %'
--
--  Se eliminan primero los dependientes (pedido, servicio, movimiento_inventario,
--  compra) que referencian cualquier entidad de prueba, y luego las entidades.
--
--  Uso:
--    psql -h localhost -U postgres -d progweb -f borrar_datos_prueba.sql
-- ============================================================================

BEGIN;

-- 1) PEDIDO: los que pertenecen a servicios de clientes de prueba,
--    o usan cocineros/platos de prueba.
DELETE FROM pedido
WHERE id_servicio IN (
          SELECT id FROM servicio WHERE id_cliente BETWEEN '1000000001' AND '1000000100'
      )
   OR id_cocinero BETWEEN '2000000001' AND '2000000020'
   OR id_plato IN (SELECT id FROM plato WHERE nombre LIKE 'Plato %');

-- 2) SERVICIO: de clientes de prueba, mesas/platos/agentes de prueba.
DELETE FROM servicio
WHERE id_cliente BETWEEN '1000000001' AND '1000000100'
   OR id_agenteservicio BETWEEN '3000000001' AND '3000000080';

-- 3) MOVIMIENTO_INVENTARIO: ingredientes de prueba, o compras de proveedores de prueba.
DELETE FROM movimiento_inventario
WHERE id_ingrediente IN (SELECT id FROM ingrediente WHERE nombre LIKE 'Ingrediente %')
   OR id_compra IN (
          SELECT id FROM compra WHERE id_proveedor BETWEEN '900000001' AND '900000100'
      );

-- 4) COMPRA: de proveedores de prueba.
DELETE FROM compra
WHERE id_proveedor BETWEEN '900000001' AND '900000100';

-- 5) Entidades de prueba (ya sin referencias).
DELETE FROM pedido WHERE id_cocinero BETWEEN '2000000001' AND '2000000020';   -- por si quedo alguno
DELETE FROM cocinero         WHERE cc BETWEEN '2000000001' AND '2000000020';
DELETE FROM agente_servicio  WHERE cc BETWEEN '3000000001' AND '3000000080';
DELETE FROM cliente          WHERE cc BETWEEN '1000000001' AND '1000000100';
DELETE FROM proveedor        WHERE nit BETWEEN '900000001' AND '900000100';
DELETE FROM plato            WHERE nombre LIKE 'Plato %';
DELETE FROM ingrediente      WHERE nombre LIKE 'Ingrediente %';

-- Nota: las mesas de prueba no tienen un patron textual distinguible (solo
-- nro_sillas). No se borran para no eliminar mesas tuyas por error.

COMMIT;
