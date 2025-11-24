// services/export_service.dart
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:share_plus/share_plus.dart';

class ExportService {
  
  // OBTENER DIRECTORIO TEMPORAL (IGUAL QUE PDF)
  static Future<Directory> obtenerDirectorioTemporal() async {
    return await getTemporaryDirectory();
  }

  // === MÉTODO DE PRUEBA USANDO LÓGICA DE PDF ===
  static Future<File?> exportarPruebaSimple() async {
    try {
      print('🧪 INICIANDO PRUEBA SIMPLE CSV (misma lógica que PDF)...');

      // Datos de prueba muy simples
      List<List<dynamic>> csvData = [
        ['PRUEBA', 'VALOR'],
        ['Test 1', '100'],
        ['Test 2', '200'],
        ['Test 3', '300'],
      ];

      String csv = const ListToCsvConverter().convert(csvData);
      print('📄 CSV de prueba generado: $csv');

      // USAR DIRECTORIO TEMPORAL (COMO PDF)
      final directory = await obtenerDirectorioTemporal();
      print('📁 Directorio temporal: ${directory.path}');
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/prueba_simple_$timestamp.csv';
      final file = File(filePath);
      
      print('💾 Guardando en temporal: $filePath');
      
      await file.writeAsString(csv, flush: true);
      
      if (await file.exists()) {
        final fileSize = await file.length();
        print('✅ PRUEBA EXITOSA - Archivo creado: ${file.path}');
        print('📏 Tamaño: $fileSize bytes');
        
        // COMPARTIR ARCHIVO (COMO PDF MUESTRA DIRECTAMENTE)
        await _compartirArchivo(file);
        
        return file;
      } else {
        print('🔴 PRUEBA FALLIDA - Archivo no creado');
        return null;
      }

    } catch (e) {
      print('🔴 ERROR EN PRUEBA: $e');
      return null;
    }
  }

  // === EXPORTAR REPORTE COMPLETO USANDO LÓGICA DE PDF ===
  static Future<File?> exportarReporteCompleto({
    required List<dynamic> ventas,
    required List<dynamic> productos,
    required List<dynamic> gastos,
    required double totalVentas,
    required double totalGastos,
    required double gananciaNeta,
  }) async {
    try {
      print('🟡 INICIANDO EXPORTACIÓN CSV (misma lógica que PDF)...');
      print('📊 Datos recibidos:');
      print('   - Ventas: ${ventas.length}');
      print('   - Productos: ${productos.length}');
      print('   - Gastos: ${gastos.length}');
      
      if (ventas.isEmpty && productos.isEmpty && gastos.isEmpty) {
        print('🔴 NO HAY DATOS PARA EXPORTAR');
        throw Exception('No hay datos para exportar');
      }

      List<List<dynamic>> csvData = [];
      
      // ENCABEZADO DEL REPORTE
      csvData.add(['REPORTE HEALTHY BROWNIES']);
      csvData.add(['Generado: ${DateTime.now()}']);
      csvData.add([]);
      
      // RESUMEN EJECUTIVO
      csvData.add(['RESUMEN EJECUTIVO']);
      csvData.add(['Total Ventas:', '\$${totalVentas.toStringAsFixed(2)}']);
      csvData.add(['Total Gastos:', '\$${totalGastos.toStringAsFixed(2)}']);
      csvData.add(['Ganancia Neta:', '\$${gananciaNeta.toStringAsFixed(2)}']);
      csvData.add([]);
      
      // VENTAS DETALLADAS
      if (ventas.isNotEmpty) {
        csvData.add(['VENTAS DETALLADAS']);
        csvData.add(['Producto', 'Cantidad', 'Precio Unitario', 'Total', 'Fecha']);
        for (var venta in ventas) {
          try {
            final producto = venta.producto?.toString() ?? 'N/A';
            final cantidad = venta.cantidadVendida ?? 0;
            final precio = venta.precioVenta ?? 0.0;
            final total = precio * cantidad;
            final fecha = DateTime.parse(venta.fecha.toString());
            
            csvData.add([
              producto,
              cantidad,
              '\$${precio.toStringAsFixed(2)}',
              '\$${total.toStringAsFixed(2)}',
              '${fecha.day}/${fecha.month}/${fecha.year}'
            ]);
          } catch (e) {
            print('Error procesando venta para reporte: $e');
            continue;
          }
        }
        csvData.add([]);
      }

      // INVENTARIO DE PRODUCTOS
      if (productos.isNotEmpty) {
        csvData.add(['INVENTARIO DE PRODUCTOS']);
        csvData.add(['Nombre', 'Precio', 'Stock', 'Stock Mínimo', 'Categoría', 'Estado']);
        for (var producto in productos) {
          try {
            final stockBajo = producto.stockBajo ?? false;
            csvData.add([
              producto.nombre?.toString() ?? 'N/A',
              '\$${producto.precio?.toStringAsFixed(2) ?? "0.00"}',
              producto.stock ?? 0,
              producto.stockMinimo ?? 0,
              producto.categoria?.toString() ?? 'General',
              stockBajo ? 'STOCK BAJO' : 'OK'
            ]);
          } catch (e) {
            print('Error procesando producto para reporte: $e');
            continue;
          }
        }
        csvData.add([]);
      }
      
      // GASTOS/INVERSIONES
      if (gastos.isNotEmpty) {
        csvData.add(['GASTOS/INVERSIONES']);
        csvData.add(['Concepto', 'Costo Unitario', 'Cantidad', 'Total', 'Fecha']);
        for (var gasto in gastos) {
          try {
            final totalGasto = (gasto.costo ?? 0.0) * (gasto.cantidad ?? 0);
            final fecha = DateTime.parse(gasto.fecha.toString());
            
            csvData.add([
              gasto.nombre?.toString() ?? 'N/A',
              '\$${gasto.costo?.toStringAsFixed(2) ?? "0.00"}',
              gasto.cantidad ?? 0,
              '\$${totalGasto.toStringAsFixed(2)}',
              '${fecha.day}/${fecha.month}/${fecha.year}'
            ]);
          } catch (e) {
            print('Error procesando gasto para reporte: $e');
            continue;
          }
        }
      }

      // Convertir a CSV
      String csv = const ListToCsvConverter().convert(csvData);
      print('📄 CSV generado, tamaño: ${csv.length} caracteres');

      // USAR DIRECTORIO TEMPORAL (COMO PDF)
      final directory = await obtenerDirectorioTemporal();
      print('📁 Directorio temporal: ${directory.path}');

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/reporte_completo_healthy_brownies_$timestamp.csv';
      final file = File(filePath);
      
      print('💾 Guardando en: $filePath');
      
      await file.writeAsString(csv, flush: true);
      
      if (await file.exists()) {
        final fileSize = await file.length();
        print('✅ Archivo CSV creado exitosamente: ${file.path}');
        print('📏 Tamaño del archivo: $fileSize bytes');
        
        // COMPARTIR ARCHIVO (COMO PDF MUESTRA DIRECTAMENTE)
        await _compartirArchivo(file);
        
        return file;
      } else {
        print('🔴 El archivo CSV no se pudo crear');
        throw Exception('El archivo CSV no se pudo crear');
      }

    } catch (e) {
      print('🔴 Error exportando reporte completo: $e');
      return null;
    }
  }

  // MÉTODO PARA COMPARTIR ARCHIVO (REEMPLAZA LA VISUALIZACIÓN DIRECTA DEL PDF)
  static Future<void> _compartirArchivo(File file) async {
    try {
      print('📤 Intentando compartir archivo CSV...');
      final xFile = XFile(file.path);
      await Share.shareXFiles(
        [xFile], 
        text: 'Reporte Healthy Brownies - CSV',
        subject: 'Reporte CSV Healthy Brownies',
      );
      print('✅ Archivo CSV compartido exitosamente');
    } catch (e) {
      print('🔴 Error al compartir CSV: $e');
      print('💾 Archivo CSV guardado en: ${file.path}');
    }
  }

  // MANTENER LOS OTROS MÉTODOS PERO ACTUALIZARLOS CON LA NUEVA LÓGICA
  static Future<File?> exportarVentasCSV(List<dynamic> ventas) async {
    try {
      // Crear datos CSV
      List<List<dynamic>> csvData = [];
      
      // Encabezados
      csvData.add([
        'PRODUCTO',
        'CANTIDAD', 
        'PRECIO UNITARIO',
        'TOTAL',
        'FECHA',
        'HORA'
      ]);

      // Datos de ventas (CON VALIDACIÓN)
      for (var venta in ventas) {
        try {
          final fecha = DateTime.parse(venta.fecha.toString());
          final producto = venta.producto?.toString() ?? 'N/A';
          final cantidad = venta.cantidadVendida ?? 0;
          final precio = venta.precioVenta ?? 0.0;
          final total = precio * cantidad;

          csvData.add([
            producto,
            cantidad,
            '\$${precio.toStringAsFixed(2)}',
            '\$${total.toStringAsFixed(2)}',
            '${fecha.day}/${fecha.month}/${fecha.year}',
            '${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}'
          ]);
        } catch (e) {
          print('Error procesando venta: $e');
          continue;
        }
      }

      // Convertir a CSV
      String csv = const ListToCsvConverter().convert(csvData);

      // USAR DIRECTORIO TEMPORAL
      final directory = await obtenerDirectorioTemporal();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/ventas_healthy_brownies_$timestamp.csv';
      final file = File(filePath);
      
      await file.writeAsString(csv, flush: true);
      
      if (await file.exists()) {
        await _compartirArchivo(file);
        return file;
      } else {
        throw Exception('El archivo no se pudo crear');
      }

    } catch (e) {
      print('Error exportando CSV: $e');
      return null;
    }
  }

  static Future<File?> exportarProductosCSV(List<dynamic> productos) async {
    try {
      List<List<dynamic>> csvData = [];
      
      // Encabezados
      csvData.add([
        'NOMBRE',
        'PRECIO',
        'STOCK ACTUAL', 
        'STOCK MÍNIMO',
        'CATEGORÍA',
        'ESTADO STOCK'
      ]);

      // Datos de productos
      for (var producto in productos) {
        try {
          final stockBajo = producto.stockBajo ?? false;
          csvData.add([
            producto.nombre?.toString() ?? 'N/A',
            '\$${producto.precio?.toStringAsFixed(2) ?? "0.00"}',
            producto.stock ?? 0,
            producto.stockMinimo ?? 0,
            producto.categoria?.toString() ?? 'General',
            stockBajo ? 'STOCK BAJO' : 'NORMAL'
          ]);
        } catch (e) {
          print('Error procesando producto: $e');
          continue;
        }
      }

      String csv = const ListToCsvConverter().convert(csvData);

      // USAR DIRECTORIO TEMPORAL
      final directory = await obtenerDirectorioTemporal();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/productos_healthy_brownies_$timestamp.csv';
      final file = File(filePath);
      
      await file.writeAsString(csv, flush: true);
      
      if (await file.exists()) {
        await _compartirArchivo(file);
        return file;
      } else {
        throw Exception('El archivo de productos no se pudo crear');
      }

    } catch (e) {
      print('Error exportando productos CSV: $e');
      return null;
    }
  }
}