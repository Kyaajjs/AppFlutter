import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/venta.dart';
import '../models/gasto.dart';
import '../models/producto_rapido.dart';

class PdfService {
  // MÉTODO NUEVO - Para mostrar PDF directamente
  static Future<void> generarYMostrarPDF({
    required List<Venta> ventas,
    required List<Gasto> gastos,
    required List<ProductoRapido> productos,
    required DateTime mes,
  }) async {
    try {
      final pdf = pw.Document();
      
      // Filtrar ventas y gastos del mes
      final ventasMes = _filtrarPorMes(ventas, mes);
      final gastosMes = _filtrarPorMesGastos(gastos, mes);
      
      // Calcular métricas del mes
      final totalVentasMes = _calcularTotalVentas(ventasMes);
      final totalGastosMes = _calcularTotalGastos(gastosMes);
      final gananciaNetaMes = totalVentasMes - totalGastosMes;
      
      // Productos más vendidos
      final productosMasVendidos = _obtenerProductosMasVendidos(ventasMes);

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            // ENCABEZADO
            _buildEncabezado(mes),
            pw.SizedBox(height: 20),
            
            // RESUMEN EJECUTIVO
            _buildResumenEjecutivo(
              totalVentasMes, 
              totalGastosMes, 
              gananciaNetaMes
            ),
            pw.SizedBox(height: 20),
            
            // GRÁFICA DE VENTAS POR DÍA (simulada)
            _buildGraficaVentas(ventasMes, mes),
            pw.SizedBox(height: 20),
            
            // PRODUCTOS MÁS VENDIDOS
            _buildProductosMasVendidos(productosMasVendidos),
            pw.SizedBox(height: 20),
            
            // DETALLE DE VENTAS
            _buildDetalleVentas(ventasMes),
            pw.SizedBox(height: 20),
            
            // DETALLE DE GASTOS
            _buildDetalleGastos(gastosMes),
            
            // PIE DE PÁGINA
            pw.SizedBox(height: 30),
            _buildPiePagina(),
          ],
        ),
      );

      // Mostrar PDF directamente
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => await pdf.save(),
      );
      
    } catch (e) {
      // ignore: avoid_print
      print('Error en generarYMostrarPDF: $e');
      rethrow;
    }
  }

  // MÉTODO ORIGINAL (para compatibilidad)
  static Future<File> generarReporteMensual({
    required List<Venta> ventas,
    required List<Gasto> gastos,
    required List<ProductoRapido> productos,
    required DateTime mes,
    required double totalVentas,
    required double totalGastos,
    required double gananciaNeta,
  }) async {
    final pdf = pw.Document();
    
    // Filtrar ventas y gastos del mes
    final ventasMes = _filtrarPorMes(ventas, mes);
    final gastosMes = _filtrarPorMesGastos(gastos, mes);
    
    // Calcular métricas del mes
    final totalVentasMes = _calcularTotalVentas(ventasMes);
    final totalGastosMes = _calcularTotalGastos(gastosMes);
    final gananciaNetaMes = totalVentasMes - totalGastosMes;
    
    // Productos más vendidos
    final productosMasVendidos = _obtenerProductosMasVendidos(ventasMes);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildEncabezado(mes),
          pw.SizedBox(height: 20),
          _buildResumenEjecutivo(totalVentasMes, totalGastosMes, gananciaNetaMes),
          pw.SizedBox(height: 20),
          _buildGraficaVentas(ventasMes, mes),
          pw.SizedBox(height: 20),
          _buildProductosMasVendidos(productosMasVendidos),
          pw.SizedBox(height: 20),
          _buildDetalleVentas(ventasMes),
          pw.SizedBox(height: 20),
          _buildDetalleGastos(gastosMes),
          pw.SizedBox(height: 30),
          _buildPiePagina(),
        ],
      ),
    );

    // Guardar el PDF con manejo de errores mejorado
    try {
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/reporte_${DateFormat('yyyy_MM').format(mes)}.pdf");
      await file.writeAsBytes(await pdf.save());
      return file;
    } catch (e) {
      // Fallback: usar DocumentsDirectory si TemporaryDirectory falla
      final output = await getApplicationDocumentsDirectory();
      final file = File("${output.path}/reporte_${DateFormat('yyyy_MM').format(mes)}.pdf");
      await file.writeAsBytes(await pdf.save());
      return file;
    }
  }

  // MÉTODOS AUXILIARES
  static List<Venta> _filtrarPorMes(List<Venta> ventas, DateTime mes) {
    return ventas.where((venta) {
      final fechaVenta = DateTime.parse(venta.fecha);
      return fechaVenta.year == mes.year && fechaVenta.month == mes.month;
    }).toList();
  }

  static List<Gasto> _filtrarPorMesGastos(List<Gasto> gastos, DateTime mes) {
    return gastos.where((gasto) {
      final fechaGasto = DateTime.parse(gasto.fecha);
      return fechaGasto.year == mes.year && fechaGasto.month == mes.month;
    }).toList();
  }

  static double _calcularTotalVentas(List<Venta> ventas) {
    return ventas.fold(0.0, (sum, venta) => sum + (venta.precioVenta * venta.cantidadVendida));
  }

  static double _calcularTotalGastos(List<Gasto> gastos) {
    return gastos.fold(0.0, (sum, gasto) => sum + (gasto.costo * gasto.cantidad));
  }

  static Map<String, int> _obtenerProductosMasVendidos(List<Venta> ventas) {
    final Map<String, int> productos = {};
    
    for (var venta in ventas) {
      productos[venta.producto] = (productos[venta.producto] ?? 0) + venta.cantidadVendida;
    }
    
    // Ordenar por cantidad vendida (descendente)
    final sortedEntries = productos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return Map.fromEntries(sortedEntries.take(5));
  }

  static pw.Widget _buildEncabezado(DateTime mes) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'HEALTHY BROWNIES',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.purple,
              ),
            ),
            pw.Text(
              DateFormat('MMMM yyyy', 'es').format(mes).toUpperCase(),
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey,
              ),
            ),
          ],
        ),
        pw.Divider(thickness: 2, color: PdfColors.purple),
        pw.SizedBox(height: 8),
        pw.Text(
          'Reporte Mensual de Ventas y Gastos',
          style: pw.TextStyle(
            fontSize: 14,
            color: PdfColors.grey700,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildResumenEjecutivo(double ventas, double gastos, double ganancia) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        children: [
          pw.Text(
            'RESUMEN EJECUTIVO',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _buildMetrica('VENTAS', ventas, PdfColors.green),
              _buildMetrica('GASTOS', gastos, PdfColors.orange),
              _buildMetrica('GANANCIA', ganancia, 
                  ganancia >= 0 ? PdfColors.blue : PdfColors.red),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMetrica(String titulo, double valor, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(
          titulo,
          style:  pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey600,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          '\$${valor.toStringAsFixed(2)}',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildGraficaVentas(List<Venta> ventas, DateTime mes) {
    final ventasPorDia = _agruparVentasPorDia(ventas, mes);
    
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'VENTAS POR DÍA',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: ventasPorDia.entries.map((entry) {
              // CORRECCIÓN: Manejar lista vacía
              final maxVenta = ventasPorDia.values.isNotEmpty 
                  ? ventasPorDia.values.reduce((a, b) => a > b ? a : b)
                  : 1.0;
              
              final altura = maxVenta > 0 ? (entry.value / maxVenta) * 50.0 : 0.0;
              
              return pw.Column(
                children: [
                  pw.Container(
                    width: 12,
                    height: altura,
                    color: PdfColors.purple,
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    entry.key.day.toString(),
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildProductosMasVendidos(Map<String, int> productos) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PRODUCTOS MÁS VENDIDOS',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 12),
          ...productos.entries.map((entry) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    entry.key,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    '${entry.value} uds',
                    style:  pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  static pw.Widget _buildDetalleVentas(List<Venta> ventas) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'DETALLE DE VENTAS (${ventas.length})',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 12),
          ...ventas.take(10).map((venta) => _buildFilaVenta(venta)),
          if (ventas.length > 10) pw.Text(
            '... y ${ventas.length - 10} ventas más',
            style:  pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFilaVenta(Venta venta) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            flex: 3,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  venta.producto,
                  style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  DateFormat('dd/MM/yyyy').format(DateTime.parse(venta.fecha)),
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                ),
              ],
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '${venta.cantidadVendida} uds',
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '\$${venta.precioVenta.toStringAsFixed(2)}',
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '\$${(venta.precioVenta * venta.cantidadVendida).toStringAsFixed(2)}',
              style:  pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green,
              ),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDetalleGastos(List<Gasto> gastos) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'DETALLE DE GASTOS (${gastos.length})',
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.purple,
            ),
          ),
          pw.SizedBox(height: 12),
          ...gastos.take(10).map((gasto) => _buildFilaGasto(gasto)),
          if (gastos.length > 10) pw.Text(
            '... y ${gastos.length - 10} gastos más',
            style:  pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFilaGasto(Gasto gasto) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            flex: 3,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  gasto.nombre,
                  style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  DateFormat('dd/MM/yyyy').format(DateTime.parse(gasto.fecha)),
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                ),
              ],
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '${gasto.cantidad} uds',
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '\$${gasto.costo.toStringAsFixed(2)}',
              style: const pw.TextStyle(fontSize: 10),
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Expanded(
            flex: 1,
            child: pw.Text(
              '\$${(gasto.costo * gasto.cantidad).toStringAsFixed(2)}',
              style:  pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange,
              ),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPiePagina() {
    return pw.Container(
      width: double.infinity,
      child: pw.Column(
        children: [
          pw.Divider(color: PdfColors.grey300),
          pw.SizedBox(height: 8),
          pw.Text(
            'Reporte generado el ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
            style:  pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
          pw.Text(
            'Healthy Brownies - Sistema de Gestión',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  static Map<DateTime, double> _agruparVentasPorDia(List<Venta> ventas, DateTime mes) {
    final Map<DateTime, double> ventasPorDia = {};
    final diasEnMes = DateTime(mes.year, mes.month + 1, 0).day;
    
    for (int dia = 1; dia <= diasEnMes; dia++) {
      ventasPorDia[DateTime(mes.year, mes.month, dia)] = 0;
    }
    
    for (var venta in ventas) {
      final fecha = DateTime.parse(venta.fecha);
      final fechaSinHora = DateTime(fecha.year, fecha.month, fecha.day);
      final totalVenta = venta.precioVenta * venta.cantidadVendida;
      
      ventasPorDia[fechaSinHora] = (ventasPorDia[fechaSinHora] ?? 0) + totalVenta;
    }
    
    return ventasPorDia;
  }
}