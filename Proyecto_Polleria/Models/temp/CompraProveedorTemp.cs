namespace Proyecto_Polleria.Models.temp
{
    // Fila del reporte "Compras por proveedor".
    // Cada fila es un item comprado (movimiento de inventario de tipo Ingreso)
    // ligado a una compra de ese proveedor.
    // Fuente: compra + movimiento_inventario + ingrediente (+ metodo_pago).
    public class CompraProveedorTemp
    {
        public string id_proveedor { get; set; } = "";   // NIT del proveedor
        public int id_compra { get; set; }
        public string descripcion { get; set; } = "";
        public string metodo_pago { get; set; } = "";
        // Ya viene formateada como texto desde SQL (la columna origen es 'date').
        public string fecha { get; set; } = "";
        public string ingrediente { get; set; } = "";
        public double cantidad { get; set; }
        public double precio_unitario { get; set; }
        public double total { get; set; }
    }
}
