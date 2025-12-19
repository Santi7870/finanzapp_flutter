enum TipoMovimiento { ingreso, gasto }

class Movimiento {
  final String descripcion;
  final double monto;
  final TipoMovimiento tipo;
  final DateTime fecha;

  Movimiento({
    required this.descripcion,
    required this.monto,
    required this.tipo,
    required this.fecha,
  });

  // -------- JSON --------

  Map<String, dynamic> toJson() {
    return {
      'descripcion': descripcion,
      'monto': monto,
      'tipo': tipo.name,
      'fecha': fecha.toIso8601String(),
    };
  }

  factory Movimiento.fromJson(Map<String, dynamic> json) {
    return Movimiento(
      descripcion: json['descripcion'],
      monto: json['monto'],
      tipo: TipoMovimiento.values
          .firstWhere((e) => e.name == json['tipo']),
      fecha: DateTime.parse(json['fecha']),
    );
  }
}
