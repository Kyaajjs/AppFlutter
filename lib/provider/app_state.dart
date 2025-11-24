import 'package:flutter/material.dart';
import '../models/gasto.dart';
import '../models/venta.dart';
import '../models/producto_rapido.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  List<Gasto> gastos = [];
  List<Venta> ventas = [];
  List<ProductoRapido> productosRapidos = [];

  AppState() {
    loadData();
  }

  Future<void> loadData() async {
    gastos = await StorageService.loadGastos();
    ventas = await StorageService.loadVentas();
    productosRapidos = await StorageService.loadProductosRapidos();
    notifyListeners();
  }

  // --- GASTOS ---
  void addGasto(Gasto g) {
    gastos.add(g);
    StorageService.saveGastos(gastos);
    notifyListeners();
  }

  void deleteGasto(int index) {
    gastos.removeAt(index);
    StorageService.saveGastos(gastos);
    notifyListeners();
  }

  // --- VENTAS ---
  void addVenta(Venta v) {
    ventas.add(v);
    StorageService.saveVentas(ventas);
    notifyListeners();
  }

  void deleteVenta(int index) {
    ventas.removeAt(index);
    StorageService.saveVentas(ventas);
    notifyListeners();
  }

  // --- PRODUCTOS RÁPIDOS ---
  void addProductoRapido(ProductoRapido producto) {
    productosRapidos.add(producto);
    StorageService.saveProductosRapidos(productosRapidos);
    notifyListeners();
  }

  void updateProductoRapido(int index, ProductoRapido producto) {
    productosRapidos[index] = producto;
    StorageService.saveProductosRapidos(productosRapidos);
    notifyListeners();
  }

  void deleteProductoRapido(int index) {
    productosRapidos.removeAt(index);
    StorageService.saveProductosRapidos(productosRapidos);
    notifyListeners();
  }

  // === NUEVOS MÉTODOS PARA INVENTARIO ===
  
  // NUEVO: Método para verificar stock bajo
  List<ProductoRapido> get productosStockBajo {
    return productosRapidos.where((producto) => producto.stockBajo).toList();
  }
  
  // NUEVO: Método para vender con control de stock
  void venderConControlStock(Venta venta) {
    // Buscar el producto y restar stock
    for (var producto in productosRapidos) {
      if (producto.nombre == venta.producto) {
        producto.restarStock(venta.cantidadVendida);
        break;
      }
    }
    
    // Agregar la venta
    addVenta(venta);
    
    // Verificar y mostrar notificación de stock bajo
    _verificarNotificacionesStock();
  }
  
  // NUEVO: Verificar notificaciones de stock bajo
  void _verificarNotificacionesStock() {
    final productosBajos = productosStockBajo;
    if (productosBajos.isNotEmpty) {
      // Aquí iría la lógica de notificaciones
      // ignore: avoid_print
      print("⚠️ ALERTA: Productos con stock bajo: ${productosBajos.map((p) => p.nombre).join(', ')}");
    }
  }
  
  // NUEVO: Reabastecer stock
  void reabastecerStock(int productoIndex, int cantidad) {
    productosRapidos[productoIndex].stock += cantidad;
    StorageService.saveProductosRapidos(productosRapidos);
    notifyListeners();
  }

  // --- REPORTES ---
  double get totalInvertido =>
      gastos.fold(0, (sum, g) => sum + (g.costo * g.cantidad));

  double get totalGanado =>
      ventas.fold(0, (sum, v) => sum + (v.precioVenta * v.cantidadVendida));

  double get gananciaNeta => totalGanado - totalInvertido;
}