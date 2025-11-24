import 'package:flutter/material.dart';
import 'package:healthybrownies/models/venta.dart';
import 'package:healthybrownies/screens/add_venta_screen.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';

class VentasScreen extends StatelessWidget {
  const VentasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Ventas")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddVentaScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: state.ventas.length,
        itemBuilder: (context, i) {
          final v = state.ventas[i];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text("${v.producto} - \$${v.precioVenta}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Cantidad: ${v.cantidadVendida}"),
                  Text("Fecha: ${v.fecha.split(' ')[0]}"), // Solo la fecha
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // BOTÓN +1 PARA INCREMENTAR
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 16),
                    ),
                    onPressed: () => _incrementarVenta(context, state, i),
                  ),
                  const SizedBox(width: 8),
                  // BOTÓN ELIMINAR
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmarEliminar(context, state, i),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _incrementarVenta(BuildContext context, AppState state, int index) {
    final venta = state.ventas[index];
    
    // Crear nueva venta con cantidad incrementada
    state.addVenta(
      Venta(
        producto: venta.producto,
        precioVenta: venta.precioVenta,
        cantidadVendida: 1, // Siempre agregar 1 unidad
        fecha: DateTime.now().toString(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("✅ ${venta.producto} +1 agregado"),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, AppState state, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar Venta"),
        content: const Text("¿Estás seguro de eliminar esta venta?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              state.deleteVenta(index);
              Navigator.pop(context);
            },
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}