using Dapper;
using Proyecto_Polleria.Data;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;

namespace Proyecto_Polleria.Repository
{
    public class ProveedorRepository
    {
        private readonly Conexion db;

        public ProveedorRepository(Conexion db)
        {
            this.db = db;
        }

        public void create(Proveedor prov)
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "INSERT INTO proveedor (nit, nombre, direccion, telefono) VALUES (@nit, @nombre, @direccion, @telefono)";
                conn.Execute(sql, prov);
            }
        }

        public List<Proveedor> GetAll()
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "SELECT * FROM proveedor";
                return conn.Query<Proveedor>(sql).ToList();
            }
        }

        public Proveedor GetById(string nit)
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "SELECT * FROM proveedor WHERE nit = @nit";
                return conn.QueryFirstOrDefault<Proveedor>(sql, new { nit });
            }
        }

        public void update(Proveedor prov)
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "UPDATE proveedor SET nombre = @nombre, direccion = @direccion, telefono = @telefono WHERE nit = @nit";
                conn.Execute(sql, prov);
            }
        }

        public int delete(string nit)
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "DELETE FROM proveedor WHERE nit = @nit";
                return conn.Execute(sql, new { nit });
            }
        }

        // Solo lectura: compras del proveedor (un renglon por item comprado).
        // La tabla compra no tiene fecha ni monto; esos datos vienen de
        // movimiento_inventario (ingresos, tipo 1) ligados por id_compra.
        // No altera ninguna logica existente.
        public List<CompraProveedorTemp> GetComprasPorProveedor()
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = @"SELECT  c.id_proveedor                     AS id_proveedor,
                                    c.id                               AS id_compra,
                                    c.descripcion                      AS descripcion,
                                    mp.metodo                          AS metodo_pago,
                                    to_char(m.fecha::timestamp, 'YYYY-MM-DD HH24:MI') AS fecha,
                                    i.nombre                           AS ingrediente,
                                    m.cantidad                         AS cantidad,
                                    m.precio_unitario                  AS precio_unitario,
                                    (m.cantidad * m.precio_unitario)   AS total
                            FROM compra c
                            INNER JOIN movimiento_inventario m ON m.id_compra = c.id
                            INNER JOIN ingrediente i           ON m.id_ingrediente = i.id
                            LEFT  JOIN metodo_pago mp          ON c.id_metodo_pago = mp.id
                            WHERE m.id_tipo_movimiento = 1
                            ORDER BY m.fecha DESC, c.id DESC";
                return conn.Query<CompraProveedorTemp>(sql).ToList();
            }
        }
    }
}
