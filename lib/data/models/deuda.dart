import 'package:equatable/equatable.dart';

class Deuda extends Equatable {
  const Deuda({
    required this.nombre,
    required this.tipo,
    this.saldo,
    this.tea,
    this.cuota,
    this.cuotasRestantes,
    this.prioridad,
    this.nota = '',
  });

  final String nombre;

  /// "Tarjeta" u "Otra".
  final String tipo;
  final double? saldo;

  /// Como fracción: 0.6478 = 64.78 %.
  final double? tea;
  final double? cuota;
  final int? cuotasRestantes;
  final int? prioridad;
  final String nota;

  bool get esTarjeta => tipo.toLowerCase().startsWith('tarjeta');

  @override
  List<Object?> get props =>
      [nombre, tipo, saldo, tea, cuota, cuotasRestantes, prioridad, nota];
}

class Pago extends Equatable {
  const Pago({
    required this.id,
    required this.fecha,
    required this.deuda,
    required this.monto,
    this.nota = '',
  });

  final String id;
  final DateTime fecha;
  final String deuda;
  final double monto;
  final String nota;

  @override
  List<Object?> get props => [id, fecha, deuda, monto, nota];
}
