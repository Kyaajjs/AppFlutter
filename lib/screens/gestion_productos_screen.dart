import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../provider/app_state.dart';
import '../models/producto_rapido.dart';

class GestionProductosScreen extends StatefulWidget {
  const GestionProductosScreen({super.key});

  @override
  State<GestionProductosScreen> createState() => _GestionProductosScreenState();
}

class _GestionProductosScreenState extends State<GestionProductosScreen> {
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  final _stockMinimoController = TextEditingController();
  final _categoriaController = TextEditingController();
  File? _imagenSeleccionada;
  final ImagePicker _picker = ImagePicker();
  int? _indiceEdicion;

  // FILTROS NUEVOS
  String _filtroCategoria = "Todas";
  String _filtroStock = "Todos";
  String _ordenamiento = "Nombre";

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _stockMinimoController.dispose();
    _categoriaController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagenSeleccionada = File(image.path);
      });
    }
  }

  void _limpiarFormulario() {
    _nombreController.clear();
    _precioController.clear();
    _stockController.clear();
    _stockMinimoController.clear();
    _categoriaController.clear();
    _imagenSeleccionada = null;
    _indiceEdicion = null;
  }

  // MÉTODO PARA OBTENER PRODUCTOS FILTRADOS
  List<ProductoRapido> _getProductosFiltrados(AppState state) {
    List<ProductoRapido> productos = List.from(state.productosRapidos);

    // Filtrar por categoría
    if (_filtroCategoria != "Todas") {
      productos = productos.where((p) => p.categoria == _filtroCategoria).toList();
    }

    // Filtrar por stock
    if (_filtroStock == "Stock Bajo") {
      productos = productos.where((p) => p.stockBajo).toList();
    } else if (_filtroStock == "Sin Stock") {
      productos = productos.where((p) => p.stock == 0).toList();
    } else if (_filtroStock == "Con Stock") {
      productos = productos.where((p) => p.stock > 0).toList();
    }

    // Ordenar
    switch (_ordenamiento) {
      case "Nombre":
        productos.sort((a, b) => a.nombre.compareTo(b.nombre));
        break;
      case "Precio ↑":
        productos.sort((a, b) => a.precio.compareTo(b.precio));
        break;
      case "Precio ↓":
        productos.sort((a, b) => b.precio.compareTo(a.precio));
        break;
      case "Stock ↑":
        productos.sort((a, b) => a.stock.compareTo(b.stock));
        break;
      case "Stock ↓":
        productos.sort((a, b) => b.stock.compareTo(a.stock));
        break;
    }

    return productos;
  }

  // OBTENER CATEGORÍAS ÚNICAS
  List<String> _getCategorias(AppState state) {
    final categorias = state.productosRapidos.map((p) => p.categoria).toSet().toList();
    categorias.sort();
    return ["Todas", ...categorias];
  }

  void _mostrarDialogoProducto(BuildContext context, {int? indice}) {
    final state = Provider.of<AppState>(context, listen: false);
    final productosFiltrados = _getProductosFiltrados(state);
    
    // Si estamos editando, usar el índice de la lista filtrada
    int? indiceReal;
    if (indice != null) {
      final productoFiltrado = productosFiltrados[indice];
      indiceReal = state.productosRapidos.indexWhere((p) => p.nombre == productoFiltrado.nombre);
    }
    
    if (indiceReal != null) {
      final producto = state.productosRapidos[indiceReal];
      _nombreController.text = producto.nombre;
      _precioController.text = producto.precio.toString();
      _stockController.text = producto.stock.toString();
      _stockMinimoController.text = producto.stockMinimo.toString();
      _categoriaController.text = producto.categoria;
      _imagenSeleccionada = producto.imagenUrl != null ? File(producto.imagenUrl!) : null;
      _indiceEdicion = indiceReal;
    } else {
      _limpiarFormulario();
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(_indiceEdicion != null ? "Editar Producto" : "Agregar Producto"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _seleccionarImagen,
                  child: Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: _imagenSeleccionada == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, 
                                  color: Colors.grey.shade600),
                              const SizedBox(height: 8),
                              Text("Agregar\nImagen", 
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey.shade600)),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(_imagenSeleccionada!, 
                                fit: BoxFit.cover),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: "Nombre del producto",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _precioController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: "Precio",
                    prefixText: "\$",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Stock actual",
                    hintText: "0",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _stockMinimoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Stock mínimo para alertas",
                    hintText: "5",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _categoriaController,
                  decoration: const InputDecoration(
                    labelText: "Categoría",
                    hintText: "Bebidas, Postres, Combos...",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _limpiarFormulario();
                Navigator.pop(context);
              },
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                final nombre = _nombreController.text.trim();
                final precio = double.tryParse(_precioController.text) ?? 0.0;
                final stock = int.tryParse(_stockController.text) ?? 0;
                final stockMinimo = int.tryParse(_stockMinimoController.text) ?? 5;
                final categoria = _categoriaController.text.trim().isEmpty 
                    ? "General" 
                    : _categoriaController.text.trim();
                
                if (nombre.isNotEmpty && precio > 0) {
                  final producto = ProductoRapido(
                    nombre: nombre, 
                    precio: precio,
                    imagenUrl: _imagenSeleccionada?.path,
                    stock: stock,
                    stockMinimo: stockMinimo,
                    categoria: categoria,
                  );

                  if (_indiceEdicion != null) {
                    state.updateProductoRapido(_indiceEdicion!, producto);
                  } else {
                    state.addProductoRapido(producto);
                  }
                  
                  _limpiarFormulario();
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Por favor completa todos los campos requeridos"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Text(_indiceEdicion != null ? "Guardar" : "Agregar"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final productosFiltrados = _getProductosFiltrados(state);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestión de Productos"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (state.productosRapidos.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _mostrarFiltros(context),
            ),
        ],
      ),
      body: state.productosRapidos.isEmpty
          ? _buildEmptyState()
          : _buildListaProductos(state, productosFiltrados),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogoProducto(context),
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          const Text(
            "No hay productos",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Toca el botón + para agregar tus productos",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildListaProductos(AppState state, List<ProductoRapido> productosFiltrados) {
    return Column(
      children: [
        // Resumen de productos
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.shade50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildResumenItem(
                "Total",
                state.productosRapidos.length.toString(),
                Icons.inventory_2,
                Colors.blue,
              ),
              _buildResumenItem(
                "Stock Bajo",
                state.productosRapidos.where((p) => p.stockBajo).length.toString(),
                Icons.warning,
                Colors.orange,
              ),
              _buildResumenItem(
                "Filtrados",
                productosFiltrados.length.toString(),
                Icons.filter_alt,
                Colors.deepPurple,
              ),
            ],
          ),
        ),

        // Indicador de filtros activos
        if (_filtroCategoria != "Todas" || _filtroStock != "Todos")
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                Icon(Icons.filter_alt, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Text(
                  "Filtros: ${_filtroCategoria != "Todas" ? _filtroCategoria : ""}${_filtroCategoria != "Todas" && _filtroStock != "Todos" ? " • " : ""}${_filtroStock != "Todos" ? _filtroStock : ""} • $_ordenamiento",
                  style: TextStyle(
                    color: Colors.blue.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _limpiarFiltros,
                  child: Text(
                    "Limpiar",
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        
        // Lista de productos
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: productosFiltrados.length,
            itemBuilder: (context, index) {
              final producto = productosFiltrados[index];
              return _buildProductoCard(context, state, producto, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResumenItem(String titulo, String valor, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          valor,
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

  Widget _buildProductoCard(BuildContext context, AppState state, 
                            ProductoRapido producto, int index) {
    final stockColor = producto.stockBajo ? Colors.orange : Colors.green;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _mostrarDialogoProducto(context, indice: index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  color: Colors.grey.shade100,
                  image: producto.imagenUrl != null
                      ? DecorationImage(
                          image: FileImage(File(producto.imagenUrl!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: producto.imagenUrl == null
                    ? const Icon(Icons.fastfood, size: 40, color: Colors.grey)
                    : null,
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "\$${producto.precio.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.inventory_2, size: 14, color: stockColor),
                      const SizedBox(width: 4),
                      Text(
                        "Stock: ${producto.stock}",
                        style: TextStyle(
                          color: stockColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  if (producto.stockBajo) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Stock bajo!",
                      style: TextStyle(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () => _mostrarDialogoProducto(context, indice: index),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                          onPressed: () => _eliminarProducto(context, state, producto),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _eliminarProducto(BuildContext context, AppState state, ProductoRapido producto) {
    final index = state.productosRapidos.indexWhere((p) => p.nombre == producto.nombre);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar Producto"),
        content: Text("¿Estás seguro de eliminar ${producto.nombre}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              state.deleteProductoRapido(index);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${producto.nombre} eliminado"),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _mostrarFiltros(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    final categorias = _getCategorias(state);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.filter_alt, color: Colors.deepPurple),
              SizedBox(width: 8),
              Text("Filtros y Ordenamiento"),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // FILTRO POR CATEGORÍA
                const Text(
                  "Categoría:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: _filtroCategoria,
                  isExpanded: true,
                  items: categorias.map((categoria) {
                    return DropdownMenuItem(
                      value: categoria,
                      child: Text(categoria),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _filtroCategoria = value!;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // FILTRO POR STOCK
                const Text(
                  "Estado de Stock:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: _filtroStock,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: "Todos", child: Text("Todos")),
                    DropdownMenuItem(value: "Con Stock", child: Text("Con Stock")),
                    DropdownMenuItem(value: "Stock Bajo", child: Text("Stock Bajo")),
                    DropdownMenuItem(value: "Sin Stock", child: Text("Sin Stock")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filtroStock = value!;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // ORDENAMIENTO
                const Text(
                  "Ordenar por:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: _ordenamiento,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: "Nombre", child: Text("Nombre (A-Z)")),
                    DropdownMenuItem(value: "Precio ↑", child: Text("Precio (Menor a Mayor)")),
                    DropdownMenuItem(value: "Precio ↓", child: Text("Precio (Mayor a Menor)")),
                    DropdownMenuItem(value: "Stock ↑", child: Text("Stock (Menor a Mayor)")),
                    DropdownMenuItem(value: "Stock ↓", child: Text("Stock (Mayor a Menor)")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _ordenamiento = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _limpiarFiltros,
              child: const Text("Limpiar Filtros"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cerrar"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {}); // Refrescar la UI
              },
              child: const Text("Aplicar"),
            ),
          ],
        ),
      ),
    );
  }

  void _limpiarFiltros() {
    setState(() {
      _filtroCategoria = "Todas";
      _filtroStock = "Todos";
      _ordenamiento = "Nombre";
    });
  }
}