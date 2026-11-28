using Dapper;
using Proyecto_Polleria.Data;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;

namespace Proyecto_Polleria.Repository
{
    public class ClienteRepository
    {
        private readonly Conexion db;
        public ClienteRepository(Conexion conexion) { 
            this.db = conexion;
        }
        public void create(Cliente cli) {
            using (var conn=db.GetConnection())
            {
                conn.Open();
                var sql = "INSERT INTO cliente (cc,nombre,telefono, direccion) VALUES (@cc,@nombre,@telefono,@direccion)";
                conn.Execute(sql,cli);
            }
        }
        public List<Cliente> GetAll()
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "SELECT * FROM cliente";
                return conn.Query<Cliente>(sql).ToList();
            }
        }
        public Cliente GetById(string cc) {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "SELECT * FROM cliente WHERE cc=@cc";
                return conn.QueryFirstOrDefault<Cliente>(sql, new {cc});
            }
        }
        public void update(Cliente cli) {

            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "UPDATE cliente SET nombre = @nombre, telefono = @telefono,direccion = @direccion WHERE cc = @cc;";
                conn.Execute(sql,cli);
            }

        }
        public int delete(string cc) {

            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = "DELETE FROM cliente WHERE cc = @cc";
                return conn.Execute(sql, new { cc });

            }
        }

        // Solo lectura: ventas/compras del cliente (un renglon por pedido/plato).
        // Fuente: movimientos de ventas (servicio + pedido + plato), uniendo
        // catalogos tipo_servicio y proceso. No altera ninguna logica existente.
        public List<VentaClienteTemp> GetVentasPorCliente()
        {
            using (var conn = db.GetConnection())
            {
                conn.Open();
                var sql = @"SELECT  s.id_cliente       AS cc,
                                    s.id               AS id_servicio,
                                    s.hora_ingreso     AS hora_ingreso,
                                    s.id_mesa          AS id_mesa,
                                    ts.tipo            AS tipo_servicio,
                                    pl.nombre          AS plato,
                                    p.precio           AS precio,
                                    pr.descripcion     AS estado,
                                    p.novedad          AS novedad
                            FROM pedido p
                            INNER JOIN servicio s      ON p.id_servicio = s.id
                            INNER JOIN plato pl        ON p.id_plato = pl.id
                            LEFT  JOIN tipo_servicio ts ON s.id_tipo_servicio = ts.id
                            LEFT  JOIN proceso pr      ON p.id_proceso = pr.id
                            ORDER BY s.hora_ingreso DESC, s.id DESC";
                return conn.Query<VentaClienteTemp>(sql).ToList();
            }
        }
    }
}
