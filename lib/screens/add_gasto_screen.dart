import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/gasto.dart';
import '../provider/app_state.dart';

class AddGastoScreen extends StatelessWidget {
  const AddGastoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final costoCtrl = TextEditingController();
    final cantidadCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text("Nuevo Gasto")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nombreCtrl, decoration: const InputDecoration(labelText: "Nombre")),
            TextField(controller: costoCtrl, decoration: const InputDecoration(labelText: "Costo")),
            TextField(controller: cantidadCtrl, decoration: const InputDecoration(labelText: "Cantidad")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Provider.of<AppState>(context, listen: false).addGasto(
                  Gasto(
                    nombre: nombreCtrl.text,
                    costo: double.parse(costoCtrl.text),
                    cantidad: int.parse(cantidadCtrl.text),
                    fecha: DateTime.now().toString(),
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text("Guardar"),
            ),
          ],
        ),
      ),
    );
  }
}
