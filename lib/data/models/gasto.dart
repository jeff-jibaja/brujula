import 'package:equatable/equatable.dart';

import '../../core/config/app_config.dart';

class Gasto extends Equatable {
  const Gasto({
    required this.id,
    required this.fecha,
    required this.categoria,
    required this.descripcion,
    required this.monto,
    required this.metodo,
  });

  final String id;
  final DateTime fecha;
  final String categoria;
  final String descripcion;
  final double monto;
  final String metodo;

  bool get conTarjeta => AppConfig.esTarjetaCredito(metodo);

  @override
  List<Object?> get props => [id, fecha, categoria, descripcion, monto, metodo];
}
