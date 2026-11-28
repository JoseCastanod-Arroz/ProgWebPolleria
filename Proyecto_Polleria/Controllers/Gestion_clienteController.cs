using Microsoft.AspNetCore.Mvc;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;
using Proyecto_Polleria.Services;

namespace Proyecto_Polleria.Controllers
{
    public class Gestion_clienteController : Controller
    {
        private readonly ClienteService _service;

        public Gestion_clienteController(ClienteService service)
        {
            _service = service;
        }

        public IActionResult Registrar()
        {

            return View();
        }

        public IActionResult Consultar()
        {
            List<Cliente> clie = _service.GetAll();
            return View(clie);
        }

        // Reporte de Clientes = Compras/Ventas por cliente.
        // Se ingresa la cedula (cc) como filtro de texto y devuelve lo que ese
        // cliente ha consumido (movimientos de ventas: servicio + pedido).
        public IActionResult Reporte()
        {
            var ventas = _service.GetVentasPorCliente();

            var cfg = new ReporteConfig
            {
                Titulo = "Compras por Cliente",
                FechaCampo = "hora_ingreso",
                // Filtro de texto por cedula del cliente.
                FiltroTextoCampo = "cc",
                FiltroTextoLabel = "Cédula del cliente",
                Columnas = new()
                {
                    new("cc", "Cédula"),
                    new("id_servicio", "Servicio"),
                    new("hora_ingreso", "Fecha"),
                    new("mesa", "Mesa"),
                    new("tipo_servicio", "Tipo servicio"),
                    new("plato", "Plato"),
                    new("precio", "Precio"),
                    new("estado", "Estado")
                },
                Agrupaciones = new()
                {
                    new("plato", "Plato"),
                    new("tipo_servicio", "Tipo de servicio"),
                    new("estado", "Estado")
                },
                Numericos = new()
                {
                    new("precio", "Precio")
                }
            };

            cfg.Data = ventas.Select(v => new Dictionary<string, object?>
            {
                ["cc"] = v.cc,
                ["id_servicio"] = v.id_servicio,
                ["hora_ingreso"] = v.hora_ingreso.ToString("yyyy-MM-dd HH:mm"),
                ["mesa"] = "Mesa " + v.id_mesa,
                ["tipo_servicio"] = v.tipo_servicio,
                ["plato"] = v.plato,
                ["precio"] = v.precio,
                ["estado"] = v.estado
            }).ToList();

            return View(cfg);
        }

        [HttpGet]
        public IActionResult Actualizar(string? cc_buscar)
        {
            if (string.IsNullOrEmpty(cc_buscar))
                return View();

            Cliente clie = _service.GetById(cc_buscar);
            if (clie == null) { 
                ViewBag.mensaje = "Cliente No encontrado";
            }
            else
            {
                return View(clie);
            }
            return View();
        }

        public IActionResult Eliminar()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Registrar(string cc, string nombre, string telefono, string direccion)
        {
            Cliente clie = new Cliente(cc, nombre, telefono, direccion);
            if (!_service.Crear(clie))
            {
                ViewBag.mensajereg = "Cliente ya asignado";
            }
            return View();
        }

        [HttpPost]
        public IActionResult Actualizar(Cliente clie) 
        {
            _service.Update(clie);
            return View();
        }

        [HttpPost]
        public IActionResult Eliminar(string cc)
        {
            bool flag = _service.Delete(cc);
            if (!flag)
            {
                ViewBag.mensajeEliminar = "Cliente no encontrado";
            }
            return View();
        }
    }
}
