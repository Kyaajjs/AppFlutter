import 'package:flutter/material.dart';
import 'package:healthybrownies/models/gasto.dart';
import 'package:healthybrownies/models/venta.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../provider/app_state.dart';
import '../services/pdf_service.dart';
import '../services/export_service.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _mesSeleccionado = DateTime.now();
  bool _generandoPDF = false;
  bool _exportandoCSV = false;
  String _filtroVentas = 'mes'; // 'dia', 'semana', 'mes'

  Future<void> _generarYMostrarPDF() async {
    setState(() {
      _generandoPDF = true;
    });

    try {
      final state = Provider.of<AppState>(context, listen: false);
      
      await PdfService.generarYMostrarPDF(
        ventas: state.ventas,
        gastos: state.gastos,
        productos: state.productosRapidos,
        mes: _mesSeleccionado,
      );
      
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al generar PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _generandoPDF = false;
      });
    }
  }

  Future<void> _exportarReporteCompleto() async {
    setState(() {
      _exportandoCSV = true;
    });

    try {
      final state = Provider.of<AppState>(context, listen: false);
      final ventasMes = _filtrarVentasPorMes(state.ventas, _mesSeleccionado);
      final gastosMes = _filtrarGastosPorMes(state.gastos, _mesSeleccionado);
      final totalVentasMes = _calcularTotalVentas(ventasMes);
      final totalGastosMes = _calcularTotalGastos(gastosMes);
      final gananciaNeta = totalVentasMes - totalGastosMes;

      final file = await ExportService.exportarReporteCompleto(
        ventas: ventasMes,
        productos: state.productosRapidos,
        gastos: gastosMes,
        totalVentas: totalVentasMes,
        totalGastos: totalGastosMes,
        gananciaNeta: gananciaNeta,
      );

      if (file != null) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reporte exportado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar el reporte'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al exportar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _exportandoCSV = false;
      });
    }
  }

  Future<void> _seleccionarMes() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _mesSeleccionado,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDatePickerMode: DatePickerMode.year,
    );
    
    if (picked != null && picked != _mesSeleccionado) {
      setState(() {
        _mesSeleccionado = picked;
      });
    }
  }

  // Obtener ventas según el filtro seleccionado
  List<Venta> _obtenerVentasFiltradas(List<Venta> ventas) {
    switch (_filtroVentas) {
      case 'dia':
        return _filtrarVentasPorDia(ventas, DateTime.now());
      case 'semana':
        return _filtrarVentasPorSemana(ventas, DateTime.now());
      case 'mes':
      default:
        return _filtrarVentasPorMes(ventas, _mesSeleccionado);
    }
  }

  // Obtener título según el filtro
  String _obtenerTituloVentas() {
    switch (_filtroVentas) {
      case 'dia':
        return 'VENTAS DE HOY';
      case 'semana':
        return 'VENTAS DE LA SEMANA';
      case 'mes':
      default:
        return 'VENTAS DEL MES';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final ventasMes = _filtrarVentasPorMes(state.ventas, _mesSeleccionado);
    final gastosMes = _filtrarGastosPorMes(state.gastos, _mesSeleccionado);
    final totalVentasMes = _calcularTotalVentas(ventasMes);
    final totalGastosMes = _calcularTotalGastos(gastosMes);
    final gananciaMes = totalVentasMes - totalGastosMes;
    
    final ventasFiltradas = _obtenerVentasFiltradas(state.ventas);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Mensuales'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SELECTOR DE MES
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'SELECCIONAR MES',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.calendar_today, color: Colors.deepPurple),
                      title: Text(
                        DateFormat('MMMM yyyy', 'es').format(_mesSeleccionado),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: _seleccionarMes,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // RESUMEN DEL MES
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RESUMEN DEL MES',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildResumenItem('Total Ventas', totalVentasMes, Colors.green),
                    _buildResumenItem('Total Gastos', totalGastosMes, Colors.orange),
                    _buildResumenItem('Ganancia Neta', gananciaMes, 
                        gananciaMes >= 0 ? Colors.blue : Colors.red),
                    const SizedBox(height: 8),
                    _buildEstadisticas(ventasMes.length, gastosMes.length),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // TABLA DE VENTAS DETALLADAS
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER DE LA TABLA CON FILTROS
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _obtenerTituloVentas(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // FILTROS DE TIEMPO
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildFiltroChip('Día', 'dia'),
                              const SizedBox(width: 4),
                              _buildFiltroChip('Semana', 'semana'),
                              const SizedBox(width: 4),
                              _buildFiltroChip('Mes', 'mes'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // TABLA DE VENTAS
                    if (ventasFiltradas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No hay ventas en este período',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: MaterialStateProperty.all(Colors.deepPurple.shade50),
                              columnSpacing: 20,
                              dataRowMinHeight: 40,
                              dataRowMaxHeight: 60,
                              columns: const [
                                DataColumn(
                                  label: Text(
                                    'Fecha', 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Producto', 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Cantidad', 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Precio', 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Total', 
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                              rows: ventasFiltradas.map((venta) {
                                final fecha = DateTime.parse(venta.fecha);
                                final total = venta.precioVenta * venta.cantidadVendida;
                                
                                return DataRow(cells: [
                                  DataCell(
                                    Text(
                                      DateFormat('dd/MM HH:mm').format(fecha),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      venta.producto,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: Text(
                                        venta.cantidadVendida.toString(),
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: Text(
                                        '\$${venta.precioVenta.toStringAsFixed(2)}',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Center(
                                      child: Text(
                                        '\$${total.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                      ),

                    // RESUMEN DE VENTAS FILTRADAS
                    if (ventasFiltradas.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      _buildResumenVentasFiltradas(ventasFiltradas),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // BOTONES DE EXPORTACIÓN
            Column(
              children: [
                // BOTÓN GENERAR PDF
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: _generandoPDF 
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.picture_as_pdf),
                    label: Text(
                      _generandoPDF ? 'GENERANDO PDF...' : 'GENERAR REPORTE PDF',
                    ),
                    onPressed: _generandoPDF ? null : _generarYMostrarPDF,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // BOTÓN EXPORTAR CSV
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: _exportandoCSV 
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.table_chart),
                    label: Text(
                      _exportandoCSV ? 'EXPORTANDO CSV...' : 'EXPORTAR A CSV/EXCEL',
                    ),
                    onPressed: _exportandoCSV ? null : _exportarReporteCompleto,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // INFORMACIÓN ADICIONAL
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INFORMACIÓN DEL REPORTE',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Resumen ejecutivo con métricas clave\n'
                      '• Gráfica de ventas por día\n'
                      '• Top 5 productos más vendidos\n'
                      '• Detalle de ventas y gastos\n'
                      '• Formato profesional listo para imprimir\n'
                      '• Exportación a Excel/CSV para análisis',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET PARA FILTROS
  Widget _buildFiltroChip(String texto, String valor) {
    final bool seleccionado = _filtroVentas == valor;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _filtroVentas = valor;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: seleccionado ? Colors.deepPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: seleccionado ? Colors.deepPurple : Colors.grey.shade300,
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: seleccionado ? Colors.white : Colors.deepPurple,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // RESUMEN DE VENTAS FILTRADAS
  Widget _buildResumenVentasFiltradas(List<Venta> ventas) {
    final totalVentas = _calcularTotalVentas(ventas);
    final totalProductos = ventas.fold(0, (sum, venta) => sum + venta.cantidadVendida);
    final productosUnicos = ventas.map((v) => v.producto).toSet().length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildMiniResumen('Total', '\$${totalVentas.toStringAsFixed(2)}', Colors.green),
        _buildMiniResumen('Productos', totalProductos.toString(), Colors.blue),
        _buildMiniResumen('Tipos', productosUnicos.toString(), Colors.orange),
      ],
    );
  }

  Widget _buildMiniResumen(String titulo, String valor, Color color) {
    return Column(
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildResumenItem(String titulo, double valor, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            '\$${valor.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ));
  }

  Widget _buildEstadisticas(int totalVentas, int totalGastos) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildEstadisticaItem('Ventas', totalVentas, Icons.shopping_cart, Colors.green),
        _buildEstadisticaItem('Gastos', totalGastos, Icons.receipt, Colors.orange),
      ],
    );
  }

  Widget _buildEstadisticaItem(String titulo, int cantidad, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          cantidad.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          titulo,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  // FILTROS DE VENTAS
  List<Venta> _filtrarVentasPorDia(List<Venta> ventas, DateTime dia) {
    return ventas.where((venta) {
      final fechaVenta = DateTime.parse(venta.fecha);
      return fechaVenta.year == dia.year && 
             fechaVenta.month == dia.month && 
             fechaVenta.day == dia.day;
    }).toList();
  }

  List<Venta> _filtrarVentasPorSemana(List<Venta> ventas, DateTime fecha) {
    final inicioSemana = fecha.subtract(Duration(days: fecha.weekday - 1));
    final finSemana = inicioSemana.add(const Duration(days: 6));
    
    return ventas.where((venta) {
      final fechaVenta = DateTime.parse(venta.fecha);
      return fechaVenta.isAfter(inicioSemana.subtract(const Duration(days: 1))) && 
             fechaVenta.isBefore(finSemana.add(const Duration(days: 1)));
    }).toList();
  }

  List<Venta> _filtrarVentasPorMes(List<Venta> ventas, DateTime mes) {
    return ventas.where((venta) {
      final fechaVenta = DateTime.parse(venta.fecha);
      return fechaVenta.year == mes.year && fechaVenta.month == mes.month;
    }).toList();
  }

  List<Gasto> _filtrarGastosPorMes(List<Gasto> gastos, DateTime mes) {
    return gastos.where((gasto) {
      final fechaGasto = DateTime.parse(gasto.fecha);
      return fechaGasto.year == mes.year && fechaGasto.month == mes.month;
    }).toList();
  }

  double _calcularTotalVentas(List<Venta> ventas) {
    return ventas.fold(0.0, (sum, venta) => sum + (venta.precioVenta * venta.cantidadVendida));
  }

  double _calcularTotalGastos(List<Gasto> gastos) {
    return gastos.fold(0.0, (sum, gasto) => sum + (gasto.costo * gasto.cantidad));
  }
}