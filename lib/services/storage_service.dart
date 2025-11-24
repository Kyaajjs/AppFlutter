import 'package:healthybrownies/models/gasto.dart';
import 'package:healthybrownies/models/venta.dart';
import 'package:healthybrownies/models/producto_rapido.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const String _gastosKey = 'gastos';
  static const String _ventasKey = 'ventas';
  static const String _productosRapidosKey = 'productos_rapidos';

  // --- GASTOS ---
  static Future<List<Gasto>> loadGastos() async {
    final prefs = await SharedPreferences.getInstance();
    final gastosJson = prefs.getString(_gastosKey);
    
    if (gastosJson != null) {
      final List<dynamic> gastosList = json.decode(gastosJson);
      return gastosList.map((g) => Gasto.fromJson(g)).toList();
    }
    
    return [];
  }

  static Future<void> saveGastos(List<Gasto> gastos) async {
    final prefs = await SharedPreferences.getInstance();
    final gastosJson = json.encode(gastos.map((g) => g.toJson()).toList());
    await prefs.setString(_gastosKey, gastosJson);
  }

  // --- VENTAS ---
  static Future<List<Venta>> loadVentas() async {
    final prefs = await SharedPreferences.getInstance();
    final ventasJson = prefs.getString(_ventasKey);
    
    if (ventasJson != null) {
      final List<dynamic> ventasList = json.decode(ventasJson);
      return ventasList.map((v) => Venta.fromJson(v)).toList();
    }
    
    return [];
  }

  static Future<void> saveVentas(List<Venta> ventas) async {
    final prefs = await SharedPreferences.getInstance();
    final ventasJson = json.encode(ventas.map((v) => v.toJson()).toList());
    await prefs.setString(_ventasKey, ventasJson);
  }

  // --- PRODUCTOS RÁPIDOS ---
  static Future<List<ProductoRapido>> loadProductosRapidos() async {
    final prefs = await SharedPreferences.getInstance();
    final productosJson = prefs.getString(_productosRapidosKey);
    
    if (productosJson != null) {
      final List<dynamic> productosList = json.decode(productosJson);
      return productosList.map((p) => ProductoRapido.fromJson(p)).toList();
    }
    
    // DATOS POR DEFECTO ACTUALIZADOS CON STOCK
    return [
      ProductoRapido(
        nombre: 'Brownie Clásico', 
        precio: 15.0, 
        stock: 20, // NUEVO
        stockMinimo: 5, // NUEVO
        categoria: "Postres", // NUEVO
      ),
      ProductoRapido(
        nombre: 'Brownie Nutella', 
        precio: 18.0, 
        stock: 15, // NUEVO
        stockMinimo: 5, // NUEVO
        categoria: "Postres", // NUEVO
      ),
      ProductoRapido(
        nombre: 'Brownie Nuez', 
        precio: 17.0, 
        stock: 12, // NUEVO
        stockMinimo: 5, // NUEVO
        categoria: "Postres", // NUEVO
      ),
      ProductoRapido(
        nombre: 'Brownie Oreo', 
        precio: 16.0, 
        stock: 8, // NUEVO
        stockMinimo: 5, // NUEVO
        categoria: "Postres", // NUEVO
      ),
    ];
  }

  static Future<void> saveProductosRapidos(List<ProductoRapido> productos) async {
    final prefs = await SharedPreferences.getInstance();
    final productosJson = json.encode(productos.map((p) => p.toJson()).toList());
    await prefs.setString(_productosRapidosKey, productosJson);
  }
}