import 'package:equatable/equatable.dart';

/// Una foto mensual del estado de una deuda, para ver su evolución.
class HistorialDeudaEntry extends Equatable {
  const HistorialDeudaEntry({
    required this.id,
    required this.fecha,
    required this.deuda,
    required this.saldo,
    this.tea,
    this.cuota,
    this.cuotasRestantes,
    this.nota = '',
  });

  final String id;
  final DateTime fecha;

  /// Nombre de la deuda (coincide con `Deuda.nombre`).
  final String deuda;
  final double saldo;

  /// Como fracción: 0.6478 = 64.78 %.
  final double? tea;
  final double? cuota;
  final int? cuotasRestantes;
  final String nota;

  @override
  List<Object?> get props =>
      [id, fecha, deuda, saldo, tea, cuota, cuotasRestantes, nota];
}
