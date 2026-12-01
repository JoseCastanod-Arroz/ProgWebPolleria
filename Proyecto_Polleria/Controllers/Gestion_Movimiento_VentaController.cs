using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;
using Proyecto_Polleria.Models.tempGraficos;
using Proyecto_Polleria.Services;

namespace Proyecto_Polleria.Controllers
{
    public class Gestion_Movimiento_VentaController : Controller
    {
        public readonly MesaService mesaService;
        public readonly TrabajadorService trabajadorService;
        public readonly Registrar_IngresoService servicioService;
        public readonly ProcesoService procesoService;
        public readonly PlatoService platoService;
        public readonly PedidoService pedidoService;
        public readonly ClienteService clienteService;

        public Gestion_Movimiento_VentaController(MesaService mesaService, TrabajadorService trabajadorService, Registrar_IngresoService ris, ProcesoService procesoService, PlatoService platoService, PedidoService pedidoService, ClienteService clienteService)
        {
            this.servicioService = ris;
            this.mesaService = mesaService;
            this.trabajadorService = trabajadorService;
            this.procesoService = procesoService;
            this.platoService = platoService;
            this.pedidoService = pedidoService;
            this.clienteService = clienteService;
        }

        private void CargarListasIngreso()
        {
            ViewBag.Mesas = new SelectList(mesaService.MesaLibres(), "id", "DescripcionMesa");
            ViewBag.Meseros = new SelectList(trabajadorService.GetAllMesero(), "cc", "nombre");
        }

        [HttpGet]
        public IActionResult Registrar_Ingreso()
        {
            CargarListasIngreso();
            return View();
        }
        [HttpPost]
        public IActionResult Registrar_Ingreso(Registrar_IngresoTemp tmp)
        {
            // Validar que el cliente exista antes de crear el servicio (FK id_cliente).
            if (string.IsNullOrWhiteSpace(tmp.id_cliente) || clienteService.GetById(tmp.id_cliente) == null)
            {
                CargarListasIngreso();
                ViewBag.mensaje = $"El cliente con cédula '{tmp.id_cliente}' no está registrado. Regístrelo primero en el módulo de Clientes.";
                return View(tmp);
            }

            Servicio servicio = new Servicio();
            servicio.id_mesa = tmp.id_mesa;
            servicio.id_agenteservicio = tmp.id_agentesevicio;
            servicio.id_cliente = tmp.id_cliente;
            servicioService.Crear(servicio);
            return RedirectToAction("Registrar_Ingreso");
        }
        [HttpGet]
        public IActionResult Registrar_Pedido()
        {
            List<Proceso> procesos = procesoService.GetAll();
            List<Trabajador> cocineros = trabajadorService.GetAllCocineros();
            List<Servicio> servicios = servicioService.ServciciosActivos();
            List<Plato> platos = platoService.GetAll();
            ViewBag.Servicios = new SelectList(servicios, "id", "DescripcionServicio");
            ViewBag.Platos = new SelectList(platos, "id", "nombre");
            ViewBag.Cocineros = new SelectList(cocineros, "cc", "nombre");
            ViewBag.Procesos = new SelectList(procesos, "id", "descripcion");
            return View();
        }

        [HttpPost]
        public IActionResult Registrar_Pedido(Registrar_PedidoTemp tmp)
        {
            Pedido pedido = new Pedido();
            pedido.novedad = tmp.novedad;
            pedido.id_proceso = tmp.id_proceso;
            pedido.id_cocinero = tmp.id_cocinero;
            pedido.id_servicio = tmp.id_servicio;
            pedido.id_plato = tmp.id_plato;
            pedidoService.Crear(pedido);
            return RedirectToAction("Registrar_Pedido");
        }
        [HttpGet]
        public IActionResult Registrar_Salida()
        {
            // Solo servicios cuyos pedidos esten todos entregados (proceso 2).
            List<Servicio> servicios = servicioService.ServiciosEntregados();
            ViewBag.Servicios = new SelectList(servicios, "id", "DescripcionServicio");
            return View();
        }
        [HttpPost]
        public IActionResult Registrar_Salida(Servicio ser)
        {
            ViewBag.TotalServicio = servicioService.TotalPedido(ser.id);
            List<Servicio> servicios = servicioService.ServiciosEntregados();
            ViewBag.Servicios = new SelectList(servicios, "id", "DescripcionServicio");
            return View(ser);
        }
        [HttpPost]
        public IActionResult ConfirmarSalida(Servicio ser)
        {
            Servicio serv = new Servicio();
            serv.id = ser.id;
            servicioService.RegistrarSalida(serv);
            return RedirectToAction("Registrar_Salida");

        }
        [HttpGet]
        public IActionResult Consultar_Servicios()
        {
            List<Servicio> historial = servicioService.GetHistorialServicios();
            return View(historial);
        }

        // Reporte reutilizable: usa la misma fuente de datos que Consultar_Servicios.
        [HttpGet]
        public IActionResult Reporte()
        {
            List<Servicio> historial = servicioService.GetHistorialServicios();

            var cfg = new ReporteConfig
            {
                Titulo = "Reporte de Ventas / Servicios",
                FechaCampo = "hora_ingreso",
                Columnas = new()
                {
                    new("id", "ID"),
                    new("mesa", "Mesa"),
                    new("id_cliente", "Cliente (CC)"),
                    new("agente", "Agente"),
                    new("hora_ingreso", "Hora ingreso"),
                    new("hora_salida", "Hora salida"),
                    new("duracion_min", "Duración (min)")
                },
                Agrupaciones = new()
                {
                    new("mesa", "Mesa"),
                    new("agente", "Agente de servicio"),
                    new("tipo_servicio", "Tipo de servicio")
                },
                Numericos = new()
                {
                    new("duracion_min", "Duración (min)")
                }
            };

            cfg.Data = historial.Select(s => new Dictionary<string, object?>
            {
                ["id"] = s.id,
                ["mesa"] = "Mesa " + s.id_mesa,
                ["id_cliente"] = s.id_cliente,
                ["agente"] = s.id_agenteservicio,
                ["tipo_servicio"] = "Tipo " + s.id_tipo_servicio,
                ["hora_ingreso"] = s.hora_ingreso.ToString("yyyy-MM-dd HH:mm"),
                ["hora_salida"] = s.hora_salida.HasValue ? s.hora_salida.Value.ToString("yyyy-MM-dd HH:mm") : "",
                ["duracion_min"] = s.hora_salida.HasValue
                    ? Math.Round((s.hora_salida.Value - s.hora_ingreso).TotalMinutes, 1)
                    : 0
            }).ToList();

            return View(cfg);
        }
        [HttpGet]
        public IActionResult DetallePedido(int idServicio)
        {
            
            List<DetallePedidoTemp> detalles = servicioService.GetDetallesPorServicio(idServicio);

           
            ViewBag.TotalConsumido = detalles.Sum(d => d.precio_plato);
            ViewBag.IdServicio = idServicio;

            return View(detalles);
        }
        [HttpGet]
        public IActionResult Monitoreo_Cocina()
        {
            var pedidosActivos = servicioService.GetPedidosCocina();
            return View(pedidosActivos);
        }
        [HttpGet]
        public IActionResult Actualizar_Proceso(int? id)
        {
            var serviciosActivos = servicioService.ServciciosActivos();
            var pedidos_existentes = servicioService.PedidosActivos();
            var procesos = procesoService.GetAll();
            ViewBag.Mesas = new SelectList(serviciosActivos, "id_mesa", "DescripcionServicio");
            ViewBag.Pedidos = new SelectList(pedidos_existentes, "id", "id");
            ViewBag.Procesos = new SelectList(procesos, "id", "descripcion");
            return View();
        }
        [HttpPost]
        public IActionResult Actualizar_Proceso(Actualizar_ProcesoTemp tmp)
        {
            int dato = tmp.id_mesa;
            var pedidos_Servicio = pedidoService.PedidosMesa(dato);
            var procesos = procesoService.GetAll();
            var serviciosActivos = servicioService.ServciciosActivos();
            ViewBag.Mesas = new SelectList(serviciosActivos, "id_mesa", "DescripcionServicio");
            ViewBag.Pedidos = new SelectList(pedidos_Servicio, "id", "id");
            ViewBag.Procesos = new SelectList(procesos, "id", "descripcion");
            return View(tmp);
        }
        [HttpPost]
        public IActionResult ActualizarEstado(Actualizar_ProcesoTemp tmp)
        {
            Pedido pedido = new Pedido();
            pedido.id = tmp.id_pedido;
            pedido.id_proceso = tmp.id_proceso;
            pedidoService.ActualizaEstado(pedido);
            return RedirectToAction("Actualizar_Proceso");
        }
        [HttpGet]
        public IActionResult Eliminar()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Eliminar(int id)
        {
            servicioService.Delete(id);


            return RedirectToAction("Actualizar_Proceso");
        }
        [HttpGet]
        public IActionResult Graficas()
        {
            Grafico_VentaTemp tmp= new Grafico_VentaTemp();
            return View(tmp);
        }
        [HttpPost]
        public IActionResult Graficas(Grafico_VentaTemp tmp)
        {
            Grafico_VentaTemp tmp2 = pedidoService.ObtenerTendencia(tmp); 
            return View(tmp2);
        }
    }
}
