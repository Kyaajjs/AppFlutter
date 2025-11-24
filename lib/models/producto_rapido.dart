class ProductoRapido {
  String nombre;
  double precio;
  String? imagenUrl;
  int stock; // NUEVO: Inventario
  int stockMinimo; // NUEVO: Stock mínimo para alertas
  String categoria; // NUEVO: Categoría del producto
  
  ProductoRapido({
    required this.nombre,
    required this.precio,
    this.imagenUrl,
    required this.stock, // NUEVO
    this.stockMinimo = 5, // NUEVO: Valor por defecto
    this.categoria = "General", // NUEVO: Categoría por defecto
  });

  Map<String, dynamic> toJson() => {
    "nombre": nombre,
    "precio": precio,
    "imagenUrl": imagenUrl,
    "stock": stock, // NUEVO
    "stockMinimo": stockMinimo, // NUEVO
    "categoria": categoria, // NUEVO
  };

  factory ProductoRapido.fromJson(Map<String, dynamic> json) => ProductoRapido(
    nombre: json["nombre"],
    precio: json["precio"].toDouble(),
    imagenUrl: json["imagenUrl"],
    stock: json["stock"] ?? 0, // NUEVO
    stockMinimo: json["stockMinimo"] ?? 5, // NUEVO
    categoria: json["categoria"] ?? "General", // NUEVO
  );

  // NUEVO: Método para verificar si hay stock bajo
  bool get stockBajo => stock <= stockMinimo;
  
  // NUEVO: Método para restar stock al vender
  void restarStock(int cantidad) {
    stock -= cantidad;
    if (stock < 0) stock = 0;
  }
}