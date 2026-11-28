using Microsoft.AspNetCore.Mvc;
using Proyecto_Polleria.Models;
using Proyecto_Polleria.Models.temp;
using Proyecto_Polleria.Services;
using System;
using System.Collections.Generic;
using System.Linq;

namespace Proyecto_Polleria.Controllers
{
    public class Gestion_inventarioController : Controller
    {
        private readonly InventarioService _service;

        public Gestion_inventarioController(InventarioService service)
        {
            _service = service;
        }

        public IActionResult Registrar()
        {
            ViewBag.ingredientes = _service.GetAllIngredientes();
            return View();
        }

        [HttpPost]
        public IActionResult Registrar(Inventario inv, int id_tipo_movimiento)
        {
            inv.fecha = DateTime.Now;
            ViewBag.mensajereg = _service.Crear(inv, id_tipo_movimiento) ? "Movimiento registrado correctamente" : "Se excede el inventario";
            ViewBag.ingredientes = _service.GetAllIngredientes();
            return View();
        }

        public IActionResult Consultar()
        {
            List<Inventario> lista = _service.GetAll();
            return View(lista);
        }

        // Reporte reutilizable: usa la misma fuente de datos que Consultar.
        public IActionResult Reporte()
        {
            List<Inventario> lista = _service.GetAll();

            var cfg = new ReporteConfig
            {
                Titulo = "Reporte de Inventario",
                FechaCampo = "fecha",
                Columnas = new()
                {
                    new("id", "ID"),
                    new("fecha", "Fecha"),
                    new("nombre_ingrediente", "Ingrediente"),
                    new("tipo_movimiento", "Tipo"),
                    new("cantidad", "Cantidad"),
                    new("precio_unitario", "Precio unitario"),
                    new("total", "Total")
                },
                Agrupaciones = new()
                {
                    new("tipo_movimiento", "Tipo de movimiento"),
                    new("nombre_ingrediente", "Ingrediente")
                },
                Numericos = new()
                {
                    new("cantidad", "Cantidad"),
                    new("precio_unitario", "Precio unitario"),
                    new("total", "Total")
                }
            };

            cfg.Data = lista.Select(i => new Dictionary<string, object?>
            {
                ["id"] = i.id,
                // Formato ISO para que el filtro de fechas del cliente lo interprete bien.
                ["fecha"] = i.fecha.ToString("yyyy-MM-dd HH:mm"),
                ["nombre_ingrediente"] = i.nombre_ingrediente,
                ["tipo_movimiento"] = i.id_tipo_movimiento == 1 ? "Ingreso" : (i.id_tipo_movimiento == 2 ? "Salida" : "Otro"),
                ["cantidad"] = i.cantidad,
                ["precio_unitario"] = i.precio_unitario,
                ["total"] = Math.Round(i.cantidad * i.precio_unitario, 2)
            }).ToList();

            return View(cfg);
        }

        [HttpGet]
        public IActionResult Actualizar(int? id_buscar)
        {
            ViewBag.ingredientes = _service.GetAllIngredientes();
            if (!id_buscar.HasValue)
                return View();

            Inventario inv = _service.GetById(id_buscar.Value);
            if (inv == null)
            {
                ViewBag.mensaje = "Movimiento no encontrado";
            }
            else
            {
                return View(inv);
            }
            return View();
        }

        [HttpPost]
        public IActionResult Actualizar(Inventario inv)
        {
            inv.fecha = DateTime.Now;
            _service.Update(inv);
            ViewBag.mensajeExito = "Movimiento actualizado correctamente";
            ViewBag.ingredientes = _service.GetAllIngredientes();
            return View();
        }

        public IActionResult Eliminar()
        {
            return View();
        }

        [HttpPost]
        public IActionResult Eliminar(int id)
        {
            bool flag = _service.Delete(id);
            if (!flag)
            {
                ViewBag.mensajeEliminar = "Movimiento no encontrado";
            }
            else
            {
                ViewBag.mensajeEliminarExito = "Movimiento eliminado correctamente";
            }
            return View();
        }
    }
}
