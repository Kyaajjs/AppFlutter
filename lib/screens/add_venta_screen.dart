import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/venta.dart';
import '../provider/app_state.dart';

class AddVentaScreen extends StatefulWidget {
  const AddVentaScreen({super.key});

  @override
  State<AddVentaScreen> createState() => _AddVentaScreenState();
}

class _AddVentaScreenState extends State<AddVentaScreen> {
  String? _productoSeleccionado;
  final _precioCtrl = TextEditingController();
  final _cantidadCtrl = TextEditingController();

  @override
  void dispose() {
    _precioCtrl.dispose();
    _cantidadCtrl.dispose();
    super.dispose();
  }

  void _guardarVenta(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    
    if (_productoSeleccionado == null || 
        _precioCtrl.text.isEmpty || 
        _cantidadCtrl.text.isEmpty) {
      _mostrarError(context, "Por favor completa todos los campos");
      return;
    }

    final precio = double.tryParse(_precioCtrl.text) ?? 0;
    final cantidad = int.tryParse(_cantidadCtrl.text) ?? 0;

    if (precio <= 0 || cantidad <= 0) {
      _mostrarError(context, "Precio y cantidad deben ser mayores a 0");
      return;
    }

    // ✅ CORREGIDO: Manejar producto no encontrado
    final producto = state.productosRapidos.firstWhere(
      (p) => p.nombre == _productoSeleccionado,
      orElse: () => state.productosRapidos.first, // Fallback al primer producto
    );

    if (cantidad > producto.stock) {
      _mostrarError(context, 
          "Stock insuficiente. Solo hay ${producto.stock} unidades disponibles");
      return;
    }

    // Crear venta
    final venta = Venta(
      producto: _productoSeleccionado!,
      precioVenta: precio, 
      cantidadVendida: cantidad,
      fecha: DateTime.now().toString(),
    );

    // ✅ USAR EL MÉTODO CORRECTO
    state.venderConControlStock(venta);

    // Mostrar confirmación
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("✅ Venta registrada: $cantidad ${producto.nombre}"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  void _mostrarError(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("❌ $mensaje"),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _actualizarPrecioSugerido(BuildContext context) {
    if (_productoSeleccionado != null) {
      final state = Provider.of<AppState>(context, listen: false);
      
      // ✅ CORREGIDO: Manejar producto no encontrado
      try {
        final producto = state.productosRapidos.firstWhere(
          (p) => p.nombre == _productoSeleccionado,
        );
        _precioCtrl.text = producto.precio.toStringAsFixed(2);
      } catch (e) {
        // Si no encuentra el producto, no hacer nada
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nueva Venta"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // SELECTOR DE PRODUCTO
            DropdownButtonFormField<String>(
              value: _productoSeleccionado,
              decoration: const InputDecoration(
                labelText: "Producto *",
                border: OutlineInputBorder(),
              ),
              items: state.productosRapidos.map((producto) {
                final stockColor = producto.stockBajo ? Colors.orange : Colors.green;
                return DropdownMenuItem(
                  value: producto.nombre,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          producto.nombre,
                          style: TextStyle(
                            color: producto.stockBajo ? Colors.orange : Colors.black,
                            fontWeight: producto.stockBajo ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Stock: ${producto.stock}",
                        style: TextStyle(
                          color: stockColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _productoSeleccionado = value;
                });
                _actualizarPrecioSugerido(context);
              },
            ),

            const SizedBox(height: 16),

            // PRECIO
            TextField(
              controller: _precioCtrl,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Precio de venta *",
                prefixText: "\$",
                border: OutlineInputBorder(),
                hintText: "0.00",
              ),
            ),

            const SizedBox(height: 16),

            // CANTIDAD
            TextField(
              controller: _cantidadCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Cantidad vendida *",
                border: OutlineInputBorder(),
                hintText: "1",
              ),
            ),

            const SizedBox(height: 24),

            // RESUMEN DE VENTA
            if (_productoSeleccionado != null && 
                _precioCtrl.text.isNotEmpty && 
                _cantidadCtrl.text.isNotEmpty)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        "Resumen de Venta",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Producto:"),
                          Text(_productoSeleccionado!),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Cantidad:"),
                          Text(_cantidadCtrl.text),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Precio unitario:"),
                          Text("\$${_precioCtrl.text}"),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total:",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "\$${((double.tryParse(_precioCtrl.text) ?? 0) * (int.tryParse(_cantidadCtrl.text) ?? 0)).toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            const Spacer(),

            // BOTÓN GUARDAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _guardarVenta(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  "REGISTRAR VENTA",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}