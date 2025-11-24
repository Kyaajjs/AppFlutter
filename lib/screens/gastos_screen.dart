import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';
import 'add_gasto_screen.dart';

class GastosScreen extends StatelessWidget {
  const GastosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Inversiones")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddGastoScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: state.gastos.length,
        itemBuilder: (context, i) {
          final g = state.gastos[i];
          return ListTile(
            title: Text("${g.nombre} - \$${g.costo} x ${g.cantidad}"),
            subtitle: Text(g.fecha),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => state.deleteGasto(i),
            ),
          );
        },
      ),
    );
  }
}
