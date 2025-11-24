import 'package:flutter/material.dart';
import 'package:healthybrownies/models/producto_rapido.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';
import '../models/venta.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, TextEditingController> _cantidadControllers = {};
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = Provider.of<AppState>(context);
    for (var producto in state.productosRapidos) {
      if (!_cantidadControllers.containsKey(producto.nombre)) {
        _cantidadControllers[producto.nombre] = TextEditingController(text: '1');
      }
    }
  }

  @override
  void dispose() {
    for (var controller in _cantidadControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _openMenuLateral() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final gananciaColor = state.gananciaNeta >= 0 ? Colors.green : Colors.red;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cake_rounded),
            SizedBox(width: 10),
            Text('Healthy Brownies'),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _openMenuLateral,
          tooltip: "Menú Principal",
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/gestion_productos'),
            tooltip: "Gestionar Productos",
          ),
        ],
      ),
      drawer: _buildMenuLateral(context),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ALERTA DE STOCK BAJO
            if (state.productosStockBajo.isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Stock bajo",
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "${state.productosStockBajo.length} producto(s) necesitan reabastecimiento",
                            style: TextStyle(
                              color: Colors.orange.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.arrow_forward, color: Colors.orange.shade700),
                      onPressed: () {
                        Navigator.pushNamed(context, '/gestion_productos');
                      },
                    ),
                  ],
                ),
              ),
            ],

            // RESUMEN FINANCIERO
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'RESUMEN FINANCIERO',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Total Invertido:', '\$${state.totalInvertido.toStringAsFixed(2)}', Colors.orange),
                    _buildInfoRow('Total Ganado:', '\$${state.totalGanado.toStringAsFixed(2)}', Colors.green),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: gananciaColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: gananciaColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'GANANCIA NETA:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '\$${state.gananciaNeta.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: gananciaColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // VENTAS RÁPIDAS
            const Row(
              children: [
                Text(
                  "VENTAS RÁPIDAS",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // GRID DE PRODUCTOS RESPONSIVE
            Expanded(
              child: state.productosRapidos.isEmpty
                  ? _buildEmptyState()
                  : GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: screenWidth < 600 ? 2 : 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: _getAspectRatio(screenWidth),
                        mainAxisExtent: _getMainAxisExtent(screenWidth),
                      ),
                      itemCount: state.productosRapidos.length,
                      itemBuilder: (context, index) {
                        final producto = state.productosRapidos[index];
                        return _buildProductoCard(context, state, producto, screenWidth);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // MENÚ LATERAL (SPLASH BAR)
  Widget _buildMenuLateral(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.deepPurple.shade50,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ENCABEZADO DEL MENÚ
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.deepPurple.shade700, Colors.deepPurple.shade400],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.cake_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Healthy Brownies',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Menú Principal',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // OPCIÓN 1: REPORTES MENSUALES
            _buildMenuItem(
              icon: Icons.analytics,
              title: 'Reportes Mensuales',
              subtitle: 'Ver reportes detallados',
              color: Colors.red,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/reportes');
              },
            ),

            // OPCIÓN 2: REGISTRAR INVERSIONES
            _buildMenuItem(
              icon: Icons.shopping_cart,
              title: 'Registrar Inversiones',
              subtitle: 'Agregar gastos e inversiones',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/gastos');
              },
            ),

            // OPCIÓN 3: VER TODAS LAS VENTAS
            _buildMenuItem(
              icon: Icons.list_alt,
              title: 'Ver Todas las Ventas',
              subtitle: 'Historial completo de ventas',
              color: Colors.green,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/ventas');
              },
            ),

            // OPCIÓN 4: GESTIÓN DE PRODUCTOS
            _buildMenuItem(
              icon: Icons.inventory_2,
              title: 'Gestión de Productos',
              subtitle: 'Administrar inventario',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/gestion_productos');
              },
            ),

            // SEPARADOR
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Divider(thickness: 1),
            ),

            // OPCIÓN 5: INFORMACIÓN
            _buildMenuItem(
              icon: Icons.info,
              title: 'Acerca de',
              subtitle: 'Información de la app',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                _mostrarAcercaDe(context);
              },
            ),

            // ESPACIO FINAL
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // WIDGET PARA ITEM DEL MENÚ
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _mostrarAcercaDe(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cake_rounded, color: Colors.deepPurple),
            SizedBox(width: 8),
            Text('Healthy Brownies'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sistema de Gestión de Ventas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Control de inventario, ventas y reportes para tu negocio de brownies saludables.'),
            SizedBox(height: 12),
            Text(
              'Funcionalidades:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('• Ventas rápidas'),
            Text('• Control de stock'),
            Text('• Reportes mensuales'),
            Text('• Gestión de gastos'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // FUNCIONES RESPONSIVE (se mantienen igual)
  double _getAspectRatio(double screenWidth) {
    if (screenWidth < 350) return 1.3;
    if (screenWidth < 600) return 1.4;
    return 1.6;
  }

  double _getMainAxisExtent(double screenWidth) {
    if (screenWidth < 350) return 180;
    if (screenWidth < 600) return 200;
    return 220;
  }

  Widget _buildInfoRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            "No hay productos configurados",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Toca el botón ⚙️ para agregar productos",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductoCard(BuildContext context, AppState state, ProductoRapido producto, double screenWidth) {
    final controller = _cantidadControllers[producto.nombre] ?? TextEditingController(text: '1');
    final stockColor = producto.stockBajo ? Colors.orange : Colors.green;
    final isSmallScreen = screenWidth < 350;

    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // NOMBRE Y PRECIO
            Column(
              children: [
                Text(
                  producto.nombre,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isSmallScreen ? 12 : 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "\$${producto.precio.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: isSmallScreen ? 14 : 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2, size: isSmallScreen ? 10 : 12, color: stockColor),
                    const SizedBox(width: 4),
                    Text(
                      "Stock: ${producto.stock}",
                      style: TextStyle(
                        color: stockColor,
                        fontSize: isSmallScreen ? 10 : 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // CONTROLES DE CANTIDAD
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.remove, size: isSmallScreen ? 12 : 14),
                  ),
                  onPressed: () {
                    int cantidad = int.tryParse(controller.text) ?? 1;
                    if (cantidad > 1) {
                      setState(() {
                        cantidad--;
                        controller.text = cantidad.toString();
                      });
                    }
                  },
                ),
                
                SizedBox(
                  width: isSmallScreen ? 30 : 40,
                  child: TextField(
                    controller: controller,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(isSmallScreen ? 2 : 4),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      if (value.isEmpty || int.tryParse(value) == null || int.parse(value) < 1) {
                        controller.text = '1';
                      }
                    },
                  ),
                ),
                
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.add, color: Colors.white, size: isSmallScreen ? 12 : 14),
                  ),
                  onPressed: () {
                    int cantidad = int.tryParse(controller.text) ?? 1;
                    setState(() {
                      cantidad++;
                      controller.text = cantidad.toString();
                    });
                  },
                ),
              ],
            ),

            // BOTÓN AGREGAR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: producto.stock > 0 ? () {
                  int cantidad = int.tryParse(controller.text) ?? 1;
                  if (cantidad <= producto.stock) {
                    _agregarVentaRapida(context, state, producto.nombre, producto.precio, cantidad);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("❌ Stock insuficiente. Solo hay ${producto.stock} unidades"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: producto.stock > 0 ? Colors.green : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 6 : 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  producto.stock > 0 ? "Agregar" : "Sin stock",
                  style: TextStyle(fontSize: isSmallScreen ? 10 : 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _agregarVentaRapida(BuildContext context, AppState state, String producto, double precio, int cantidad) {
    state.venderConControlStock(
      Venta(
        producto: producto,
        precioVenta: precio,
        cantidadVendida: cantidad,
        fecha: DateTime.now().toString(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("✅ $producto x$cantidad agregado a ventas"),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
    
    _cantidadControllers[producto]?.text = '1';
  }
}