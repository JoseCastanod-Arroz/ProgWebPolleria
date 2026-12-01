using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;
using Proyecto_Polleria.Services;
using System.Text.Json;

namespace Proyecto_Polleria.Controllers
{
    public class Gestion_Movimiento_CompraController : Controller
    {

        private static Movimiento_CompraTemp mct = new Movimiento_CompraTemp();
        private readonly InventarioService _service1;
        private readonly Movimiento_CompraService _service2;
        private readonly ProveedorService _proveedorService;

        public Gestion_Movimiento_CompraController(InventarioService service1, Movimiento_CompraService service2, ProveedorService proveedorService)
        {
            _service1 = service1;
            _service2 = service2;
            _proveedorService = proveedorService;
        }

        private void CargarProveedores()
        {
            ViewBag.Proveedores = new SelectList(_proveedorService.GetAll(), "nit", "nombre");
        }
        [HttpGet]
        public IActionResult Registrar() {
            mct.ingredientes = _service1.GetAllIngredientes();
            mct.Estado = false;
            CargarProveedores();
            return View(mct); 
        }
        [HttpPost]
        public IActionResult Registrar(Movimiento_CompraTemp nuevo)
        {
            mct.mc = nuevo.mc;
            mct.ingredientes = _service1.GetAllIngredientes();
            mct.Estado = true;
            CargarProveedores();
            return View(mct);
        }

        [HttpPost]
        public IActionResult AgregarPedido(int id_ingrediente, double cantidad, double precio_unitario, int id_tipo_movimiento)
        {
            DateTime fecha = DateTime.Now;
            Inventario inv = new Inventario(fecha, cantidad, precio_unitario, id_tipo_movimiento, id_ingrediente);
            string nombre = _service1.GetAllIngredientes().Where(x => x.id == id_ingrediente).FirstOrDefault()?.nombre;
            Console.WriteLine("ingrediente: " +nombre);
            inv.nombre_ingrediente = nombre;
            mct.pedidos.Add(inv);
            mct.ingredientes = _service1.GetAllIngredientes();
            CargarProveedores();
            return View("Registrar", mct);
        }
        [HttpPost]
        public IActionResult Confirmar()
        {
            Movimiento_Compra mc = mct.mc;
            mc.inventarios = mct.pedidos.ToArray();
            _service2.Crear(mc);
            mct = new Movimiento_CompraTemp();
            return Redirect("Registrar");
        }
        public IActionResult Consultar()
        {
            var lista = _service2.GetAll();
            return View(lista);
        }

        // Reporte reutilizable: usa la misma fuente de datos que Consultar.
        public IActionResult Reporte()
        {
            var lista = _service2.GetAll();

            var cfg = new ReporteConfig
            {
                Titulo = "Reporte de Compras",
                FechaCampo = null,
                Columnas = new()
                {
                    new("id", "ID"),
                    new("id_proveedor", "Proveedor"),
                    new("descripcion", "Descripción"),
                    new("metodo_pago", "Método de pago")
                },
                Agrupaciones = new()
                {
                    new("metodo_pago", "Método de pago"),
                    new("id_proveedor", "Proveedor")
                },
                Numericos = new()
            };

            cfg.Data = lista.Select(c => new Dictionary<string, object?>
            {
                ["id"] = c.id,
                ["id_proveedor"] = c.id_proveedor,
                ["descripcion"] = c.descripcion,
                ["metodo_pago"] = c.id_metodo_pago switch
                {
                    1 => "Efectivo",
                    2 => "Tarjeta débito",
                    3 => "Tarjeta crédito",
                    4 => "Transferencia",
                    _ => c.id_metodo_pago.ToString()
                }
            }).ToList();

            return View(cfg);
        }

        public IActionResult DetallePedidos(int id)
        {
            var pedidos = _service1.GetByIdCompra(id);
            ViewBag.id_compra = id;
            return View(pedidos);
        }

        [HttpGet]
        public IActionResult Actualizar(int? id)
        {
            if (id == null) return View(null);
            var compra = _service2.GetById(id.Value);
            if (compra == null) ViewBag.mensaje = "No se encontró la compra con ese ID.";
            return View(compra);
        }

        [HttpPost]
        public IActionResult Actualizar(Movimiento_Compra compra)
        {
            _service2.Update(compra);
            ViewBag.mensaje = "Compra actualizada correctamente.";
            return View(compra);
        }

        [HttpGet]
        public IActionResult Eliminar(int? id)
        {
            if (id == null) return View(null);
            var compra = _service2.GetById(id.Value);
            if (compra == null) ViewBag.mensaje = "No se encontró la compra con ese ID.";
            return View(compra);
        }

        [HttpPost]
        public IActionResult Eliminar(int id)
        {
            _service2.Delete(id);
            ViewBag.mensaje = "Compra eliminada correctamente.";
            return View(null);
        }
        [HttpGet]
        public IActionResult Grafica()
        {
            Grafico_CompraTemp tmp = new Grafico_CompraTemp();
            return View(tmp);
        }
        [HttpPost]
        public IActionResult Grafica(Grafico_CompraTemp tmp)
        {
            Grafico_CompraTemp tmp2 = _service1.ObtenerTendencia(tmp);
            return View(tmp2);
        }
    }
}
