class Gasto {
  String nombre;
  double costo;
  int cantidad;
  String fecha;

  Gasto({
    required this.nombre,
    required this.costo,
    required this.cantidad,
    required this.fecha,
  });

  Map<String, dynamic> toJson() => {
        "nombre": nombre,
        "costo": costo,
        "cantidad": cantidad,
        "fecha": fecha,
      };

  factory Gasto.fromJson(Map<String, dynamic> json) => Gasto(
        nombre: json["nombre"],
        costo: json["costo"],
        cantidad: json["cantidad"],
        fecha: json["fecha"],
      );
}
