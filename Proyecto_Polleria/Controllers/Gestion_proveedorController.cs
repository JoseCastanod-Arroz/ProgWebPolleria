using Microsoft.AspNetCore.Mvc;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;
using Proyecto_Polleria.Services;

namespace Proyecto_Polleria.Controllers
{
    public class Gestion_proveedorController : Controller
    {
        private readonly ProveedorService _service;

        public Gestion_proveedorController(ProveedorService service)
        {
            _service = service;
        }

        public IActionResult Registrar()
        {
            return View();
        }

        public IActionResult Consultar()
        {
            List<Proveedor> provs = _service.GetAll();
            return View(provs);
        }

        // Reporte de Proveedores = Compras por proveedor.
        // Se ingresa el NIT como filtro de texto y devuelve las compras de ese
        // proveedor (compra + movimiento_inventario de ingreso).
        public IActionResult Reporte()
        {
            var compras = _service.GetComprasPorProveedor();

            var cfg = new ReporteConfig
            {
                Titulo = "Compras por Proveedor",
                FechaCampo = "fecha",
                FiltroTextoCampo = "id_proveedor",
                FiltroTextoLabel = "NIT del proveedor",
                Columnas = new()
                {
                    new("id_proveedor", "NIT"),
                    new("id_compra", "Compra"),
                    new("fecha", "Fecha"),
                    new("ingrediente", "Ingrediente"),
                    new("cantidad", "Cantidad"),
                    new("precio_unitario", "Precio unitario"),
                    new("total", "Total"),
                    new("metodo_pago", "Método de pago")
                },
                Agrupaciones = new()
                {
                    new("ingrediente", "Ingrediente"),
                    new("metodo_pago", "Método de pago"),
                    new("id_compra", "Compra")
                },
                Numericos = new()
                {
                    new("cantidad", "Cantidad"),
                    new("precio_unitario", "Precio unitario"),
                    new("total", "Total")
                }
            };

            cfg.Data = compras.Select(c => new Dictionary<string, object?>
            {
                ["id_proveedor"] = c.id_proveedor,
                ["id_compra"] = c.id_compra,
                ["fecha"] = c.fecha,
                ["ingrediente"] = c.ingrediente,
                ["cantidad"] = c.cantidad,
                ["precio_unitario"] = c.precio_unitario,
                ["total"] = Math.Round(c.total, 2),
                ["metodo_pago"] = c.metodo_pago
            }).ToList();

            return View(cfg);
        }

        [HttpGet]
        public IActionResult Actualizar(string? nit_buscar)
        {
            if (string.IsNullOrEmpty(nit_buscar))
                return View();

            Proveedor prov = _service.GetById(nit_buscar);
            if (prov == null)
            {
                ViewBag.mensaje = "Proveedor No encontrado";
            }
            else
            {
                return View(prov);
            }
            return View();
        }

        public IActionResult Eliminar()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Registrar(string nit, string nombre, string direccion, string telefono)
        {
            Proveedor prov = new Proveedor(nit, nombre, direccion, telefono);
            if (!_service.Crear(prov))
            {
                ViewBag.mensajereg = "Proveedor ya asignado";
            }
            return View();
        }

        [HttpPost]
        public IActionResult Actualizar(Proveedor prov)
        {
            _service.Update(prov);
            return View();
        }

        [HttpPost]
        public IActionResult Eliminar(string nit)
        {
            bool flag = _service.Delete(nit);
            if (!flag)
            {
                ViewBag.mensajeEliminar = "Proveedor no encontrado";
            }
            return View();
        }
    }
}
