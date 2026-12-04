import 'package:equatable/equatable.dart';

/// Escenarios de la hoja "Flujo".
enum Escenario {
  actual('Actual'),
  reestructurado('Reestructurado'),
  venderLote('Vender lote');

  const Escenario(this.etiqueta);
  final String etiqueta;
}

class FlujoItem extends Equatable {
  const FlujoItem({
    required this.concepto,
    required this.categoria,
    required this.actual,
    required this.reestructurado,
    required this.venderLote,
    this.nota = '',
  });

  final String concepto;

  /// Ingreso, Deuda, Tarjetas, Seguros, Educación o Vida.
  final String categoria;
  final double actual;
  final double reestructurado;
  final double venderLote;
  final String nota;

  bool get esIngreso => categoria.toLowerCase() == 'ingreso';

  /// Gastos del día a día: se controlan con la hoja Gastos, no son pagos fijos.
  bool get esGastoVariable => categoria.toLowerCase() == 'vida';

  double valor(Escenario e) => switch (e) {
        Escenario.actual => actual,
        Escenario.reestructurado => reestructurado,
        Escenario.venderLote => venderLote,
      };

  @override
  List<Object?> get props =>
      [concepto, categoria, actual, reestructurado, venderLote, nota];
}

class PresupuestoItem extends Equatable {
  const PresupuestoItem({required this.categoria, required this.monto});

  final String categoria;
  final double monto;

  @override
  List<Object?> get props => [categoria, monto];
}

class PlanItem extends Equatable {
  const PlanItem({
    required this.accion,
    required this.hecho,
    this.cuando = '',
    this.impacto = '',
  });

  final String accion;
  final bool hecho;
  final String cuando;
  final String impacto;

  @override
  List<Object?> get props => [accion, hecho, cuando, impacto];
}
