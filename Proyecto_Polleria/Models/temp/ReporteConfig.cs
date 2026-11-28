namespace Proyecto_Polleria.Models.temp
{
    // Configuracion generica que alimenta el template de reporte reutilizable (_Reporte.cshtml).
    // Cada formulario solo arma esta config; el template y el JS son los mismos para todos.
    public class ReporteConfig
    {
        public string Titulo { get; set; } = "Reporte";

        // Filas de datos ya listas para mostrar/filtrar en el cliente.
        public List<Dictionary<string, object?>> Data { get; set; } = new();

        // Columnas de la tabla: key = clave en el diccionario, Label = encabezado visible.
        public List<ReporteColumna> Columnas { get; set; } = new();

        // Campo de fecha para el filtro de rango (null si el formulario no tiene fecha).
        public string? FechaCampo { get; set; }

        // Filtro de texto opcional (ej. buscar por cedula de cliente).
        // Si es null, no se muestra el campo de busqueda por texto.
        public string? FiltroTextoCampo { get; set; }
        public string? FiltroTextoLabel { get; set; }

        // Campos categoricos disponibles para "Agrupar por".
        public List<ReporteColumna> Agrupaciones { get; set; } = new();

        // Campos numericos disponibles para suma/promedio.
        public List<ReporteColumna> Numericos { get; set; } = new();
    }

    public class ReporteColumna
    {
        public string Key { get; set; } = "";
        public string Label { get; set; } = "";

        public ReporteColumna() { }
        public ReporteColumna(string key, string label) { Key = key; Label = label; }
    }
}
