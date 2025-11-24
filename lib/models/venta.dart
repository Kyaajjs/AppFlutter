class Venta {
  String producto;
  double precioVenta;
  int cantidadVendida;
  String fecha;

  Venta({
    required this.producto,
    required this.precioVenta,
    required this.cantidadVendida,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        "producto": producto,
        "precioVenta": precioVenta,
        "cantidadVendida": cantidadVendida,
        "fecha": fecha,
      };

  factory Venta.fromJson(Map<String, dynamic> json) => Venta(
        producto: json["producto"],
        precioVenta: json["precioVenta"],
        cantidadVendida: json["cantidadVendida"],
        fecha: json["fecha"],
      );
}
