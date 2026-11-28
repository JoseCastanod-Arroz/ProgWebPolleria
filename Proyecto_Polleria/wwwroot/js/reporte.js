// Motor de reportes reutilizable para todos los formularios.
// La vista inyecta window.REPORTE_CONFIG con la forma:
// {
//   titulo: string,
//   data: [ {campo: valor, ...}, ... ],
//   columnas: [ { key, label } ],              // columnas de la tabla
//   fechaCampo: string|null,                   // campo de fecha para el rango (o null)
//   agrupaciones: [ { key, label } ],          // campos categoricos para "Agrupar por"
//   numericos: [ { key, label } ]              // campos numericos para suma/promedio
// }
(function () {
    const cfg = window.REPORTE_CONFIG;
    if (!cfg) return;

    const $ = (id) => document.getElementById(id);
    let chart = null;

    // --- Utilidades ---
    function parseFecha(v) {
        if (!v) return null;
        const d = new Date(v);
        return isNaN(d.getTime()) ? null : d;
    }

    function soloFecha(d) {
        return d.toISOString().slice(0, 10);
    }

    // Aplica el filtro de texto (ej. cedula) y el rango de fechas a los datos
    function filtrarDatos() {
        let filas = cfg.data.slice();

        // Filtro de texto opcional (coincidencia por subcadena, sin distinguir mayus/minus)
        if (cfg.filtroTextoCampo && $('f_texto')) {
            const term = ($('f_texto').value || '').trim().toLowerCase();
            if (term) {
                filas = filas.filter(function (fila) {
                    const v = fila[cfg.filtroTextoCampo];
                    return v !== null && v !== undefined && String(v).toLowerCase().indexOf(term) !== -1;
                });
            }
        }

        if (cfg.fechaCampo) {
            const ini = $('f_inicio').value ? new Date($('f_inicio').value + 'T00:00:00') : null;
            const fin = $('f_fin').value ? new Date($('f_fin').value + 'T23:59:59') : null;
            filas = filas.filter(function (fila) {
                const d = parseFecha(fila[cfg.fechaCampo]);
                if (!d) return false;
                if (ini && d < ini) return false;
                if (fin && d > fin) return false;
                return true;
            });
        }
        return filas;
    }

    // Agrupa y calcula la metrica elegida
    function agregar(filas) {
        const grupoKey = $('f_grupo').value;
        const metrica = $('f_metrica').value;        // conteo | suma | promedio
        const numKey = $('f_numerico') ? $('f_numerico').value : null;

        const grupos = {};
        filas.forEach(function (fila) {
            const etiqueta = (fila[grupoKey] === null || fila[grupoKey] === undefined || fila[grupoKey] === '')
                ? '(Sin dato)'
                : String(fila[grupoKey]);
            if (!grupos[etiqueta]) grupos[etiqueta] = { count: 0, suma: 0 };
            grupos[etiqueta].count++;
            if (numKey) {
                const n = parseFloat(fila[numKey]);
                if (!isNaN(n)) grupos[etiqueta].suma += n;
            }
        });

        const labels = Object.keys(grupos).sort();
        const valores = labels.map(function (l) {
            const g = grupos[l];
            if (metrica === 'suma') return +g.suma.toFixed(2);
            if (metrica === 'promedio') return g.count ? +(g.suma / g.count).toFixed(2) : 0;
            return g.count; // conteo
        });
        return { labels: labels, valores: valores, metrica: metrica };
    }

    function etiquetaMetrica() {
        const metrica = $('f_metrica').value;
        const numSel = $('f_numerico');
        const numLabel = numSel ? numSel.options[numSel.selectedIndex].text : '';
        if (metrica === 'suma') return 'Suma de ' + numLabel;
        if (metrica === 'promedio') return 'Promedio de ' + numLabel;
        return 'Conteo';
    }

    function colores(n) {
        const base = ['#1e90ff', '#e056fd', '#2ecc71', '#f39c12', '#e74c3c', '#9b59b6', '#1abc9c', '#34495e', '#fd79a8', '#636e72'];
        const out = [];
        for (let i = 0; i < n; i++) out.push(base[i % base.length]);
        return out;
    }

    // Habilita/deshabilita el selector numerico segun la metrica
    function syncNumerico() {
        const numSel = $('f_numerico');
        if (!numSel) return;
        const metrica = $('f_metrica').value;
        numSel.disabled = (metrica === 'conteo');
    }

    function render() {
        syncNumerico();
        const filas = filtrarDatos();
        const agg = agregar(filas);
        const tipo = $('f_tipo').value;

        // --- Grafica ---
        const ctx = $('reporteChart').getContext('2d');
        if (chart) chart.destroy();
        const esTorta = (tipo === 'pie');
        chart = new Chart(ctx, {
            type: tipo,
            data: {
                labels: agg.labels,
                datasets: [{
                    label: etiquetaMetrica(),
                    data: agg.valores,
                    backgroundColor: esTorta ? colores(agg.labels.length) : 'rgba(30, 144, 255, 0.75)',
                    borderColor: esTorta ? '#fff' : '#1e90ff',
                    borderWidth: 1,
                    tension: 0.3,
                    fill: false
                }]
            },
            options: {
                responsive: true,
                animation: false,
                plugins: { legend: { display: esTorta } },
                scales: esTorta ? {} : { y: { beginAtZero: true } }
            }
        });

        renderTabla(filas);
    }

    // Tabla con los datos filtrados (columnas definidas en la config)
    function renderTabla(filas) {
        const thead = $('reporteTablaHead');
        const tbody = $('reporteTablaBody');
        thead.innerHTML = '<tr>' + cfg.columnas.map(function (c) { return '<th>' + c.label + '</th>'; }).join('') + '</tr>';
        if (!filas.length) {
            tbody.innerHTML = '<tr><td colspan="' + cfg.columnas.length + '" class="text-center">No hay datos para los filtros aplicados.</td></tr>';
            return;
        }
        tbody.innerHTML = filas.map(function (fila) {
            return '<tr>' + cfg.columnas.map(function (c) {
                let v = fila[c.key];
                if (v === null || v === undefined) v = '';
                return '<td>' + v + '</td>';
            }).join('') + '</tr>';
        }).join('');
    }

    // Resumen de filtros aplicados (texto, usado tambien en el PDF)
    function resumenFiltros() {
        const partes = [];
        if (cfg.filtroTextoCampo && $('f_texto') && $('f_texto').value.trim()) {
            partes.push('Búsqueda: "' + $('f_texto').value.trim() + '"');
        }
        if (cfg.fechaCampo) {
            const ini = $('f_inicio').value || '(inicio)';
            const fin = $('f_fin').value || '(fin)';
            partes.push('Rango: ' + ini + ' a ' + fin);
        }
        partes.push('Agrupado por: ' + $('f_grupo').options[$('f_grupo').selectedIndex].text);
        partes.push('Métrica: ' + etiquetaMetrica());
        partes.push('Gráfica: ' + $('f_tipo').options[$('f_tipo').selectedIndex].text);
        return partes.join('  |  ');
    }

    // --- PDF ---
    async function generarPdf() {
        const { jsPDF } = window.jspdf;
        const pdf = new jsPDF('p', 'mm', 'a4');
        const anchoPag = pdf.internal.pageSize.getWidth();
        const margen = 12;
        let y = margen;

        pdf.setFontSize(16);
        pdf.text(cfg.titulo, margen, y); y += 8;

        pdf.setFontSize(10);
        pdf.setTextColor(90);
        pdf.text('Fecha de generación: ' + new Date().toLocaleString(), margen, y); y += 6;

        const filtros = pdf.splitTextToSize('Filtros aplicados: ' + resumenFiltros(), anchoPag - margen * 2);
        pdf.text(filtros, margen, y); y += filtros.length * 5 + 2;
        pdf.setTextColor(0);

        // Grafica tal como se ve
        const imgChart = await html2canvas($('reporteChart'), { scale: 2, backgroundColor: '#ffffff' });
        const imgData = imgChart.toDataURL('image/png');
        const imgW = anchoPag - margen * 2;
        const imgH = imgChart.height * imgW / imgChart.width;
        pdf.addImage(imgData, 'PNG', margen, y, imgW, Math.min(imgH, 90));
        y += Math.min(imgH, 90) + 6;

        // Tabla
        const headers = cfg.columnas.map(function (c) { return c.key; });
        const body = Array.from($('reporteTablaBody').querySelectorAll('tr')).map(function (tr) {
            return Array.from(tr.querySelectorAll('td')).map(function (td) { return td.innerText; });
        });
        if (pdf.autoTable) {
            pdf.autoTable({
                startY: y,
                head: [cfg.columnas.map(function (c) { return c.label; })],
                body: body,
                styles: { fontSize: 8 },
                headStyles: { fillColor: [30, 144, 255] },
                margin: { left: margen, right: margen }
            });
        }

        pdf.save(cfg.titulo.replace(/\s+/g, '_') + '.pdf');
    }

    // --- Inicializacion ---
    document.addEventListener('DOMContentLoaded', function () {
        ['f_tipo', 'f_grupo', 'f_metrica'].forEach(function (id) {
            if ($(id)) $(id).addEventListener('change', render);
        });
        if ($('f_numerico')) $('f_numerico').addEventListener('change', render);
        if ($('f_inicio')) $('f_inicio').addEventListener('change', render);
        if ($('f_fin')) $('f_fin').addEventListener('change', render);
        if ($('f_texto')) $('f_texto').addEventListener('input', render);
        if ($('f_aplicar')) $('f_aplicar').addEventListener('click', render);
        if ($('btnPdf')) $('btnPdf').addEventListener('click', generarPdf);
        render();
    });
})();
