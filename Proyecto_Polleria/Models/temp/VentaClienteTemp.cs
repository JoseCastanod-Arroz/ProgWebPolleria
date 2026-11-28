namespace Proyecto_Polleria.Models.temp
{
    // Fila del reporte "Compras/Ventas por cliente".
    // Cada fila es un pedido (plato consumido) dentro de un servicio del cliente.
    // Fuente: servicio + pedido + plato (+ tipo_servicio, proceso).
    public class VentaClienteTemp
    {
        public string cc { get; set; } = "";          // cedula del cliente
        public int id_servicio { get; set; }
        public DateTime hora_ingreso { get; set; }
        public int id_mesa { get; set; }
        public string tipo_servicio { get; set; } = "";
        public string plato { get; set; } = "";
        public decimal precio { get; set; }
        public string estado { get; set; } = "";
        public string? novedad { get; set; }
    }
}
