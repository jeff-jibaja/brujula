import 'package:equatable/equatable.dart';

import 'deuda.dart';
import 'gasto.dart';
import 'historial_deuda.dart';
import 'plan_flujo.dart';

export 'deuda.dart';
export 'gasto.dart';
export 'historial_deuda.dart';
export 'plan_flujo.dart';

/// Todo lo que hay en el Excel, ya leído.
class FinanzasData extends Equatable {
  const FinanzasData({
    this.flujo = const [],
    this.deudas = const [],
    this.plan = const [],
    this.gastos = const [],
    this.presupuesto = const [],
    this.pagos = const [],
    this.historial = const [],
  });

  final List<FlujoItem> flujo;
  final List<Deuda> deudas;
  final List<PlanItem> plan;
  final List<Gasto> gastos;
  final List<PresupuestoItem> presupuesto;
  final List<Pago> pagos;
  final List<HistorialDeudaEntry> historial;

  // ---------- Flujo ----------

  double ingreso(Escenario e) =>
      flujo.where((f) => f.esIngreso).fold(0, (s, f) => s + f.valor(e));

  /// Deudas, tarjetas, seguros, educación: lo que pagas sí o sí cada mes.
  List<FlujoItem> pagosFijosItems() =>
      flujo.where((f) => !f.esIngreso && !f.esGastoVariable).toList();

  double pagosFijos(Escenario e) =>
      pagosFijosItems().fold(0, (s, f) => s + f.valor(e));

  /// Ingreso menos pagos fijos: lo que queda para comida, servicios, etc.
  double disponibleParaGastos(Escenario e) => ingreso(e) - pagosFijos(e);

  /// Saldo del escenario tal como está planificado en el Excel (incluye "Vida").
  double saldoPlanificado(Escenario e) =>
      ingreso(e) -
      flujo.where((f) => !f.esIngreso).fold(0.0, (s, f) => s + f.valor(e));

  // ---------- Gastos ----------

  List<Gasto> gastosDelMes(DateTime mes) {
    final lista = gastos
        .where((g) => g.fecha.year == mes.year && g.fecha.month == mes.month)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  double totalGastado(DateTime mes) =>
      gastosDelMes(mes).fold(0, (s, g) => s + g.monto);

  double totalConTarjeta(DateTime mes) => gastosDelMes(mes)
      .where((g) => g.conTarjeta)
      .fold(0, (s, g) => s + g.monto);

  Map<String, double> gastadoPorCategoria(DateTime mes) {
    final mapa = <String, double>{};
    for (final g in gastosDelMes(mes)) {
      mapa[g.categoria] = (mapa[g.categoria] ?? 0) + g.monto;
    }
    return mapa;
  }

  double totalPresupuesto() => presupuesto.fold(0, (s, p) => s + p.monto);

  /// Categorías para elegir al registrar un gasto.
  List<String> categorias() {
    final set = <String>{...presupuesto.map((p) => p.categoria)};
    if (set.isEmpty) set.addAll(['Comida', 'Servicios', 'Transporte', 'Otros']);
    if (!set.contains('Otros')) set.add('Otros');
    return set.toList();
  }

  // ---------- Deudas ----------

  List<Deuda> deudasOrdenadas() {
    final lista = [...deudas];
    lista.sort((a, b) {
      final pa = a.prioridad ?? 99;
      final pb = b.prioridad ?? 99;
      if (pa != pb) return pa.compareTo(pb);
      return (b.tea ?? 0).compareTo(a.tea ?? 0);
    });
    return lista;
  }

  double totalDeudaTarjetas() => deudas
      .where((d) => d.esTarjeta)
      .fold(0, (s, d) => s + (d.saldo ?? 0));

  List<Pago> pagosDe(String deuda) =>
      pagos.where((p) => p.deuda == deuda).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha));

  double totalPagadoA(String deuda) =>
      pagosDe(deuda).fold(0, (s, p) => s + p.monto);

  double totalPagadoEnMes(DateTime mes) => pagos
      .where((p) => p.fecha.year == mes.year && p.fecha.month == mes.month)
      .fold(0, (s, p) => s + p.monto);

  /// Historial de una deuda, del más antiguo al más reciente (para graficar).
  List<HistorialDeudaEntry> historialDe(String deuda) =>
      historial.where((h) => h.deuda == deuda).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha));

  /// Suma de todas las deudas al final de cada año (toma el último punto de
  /// cada deuda dentro de ese año), para ver la evolución año a año.
  List<(int anio, double total)> historialTotalAnual() {
    final porAnioYDeuda = <int, Map<String, HistorialDeudaEntry>>{};
    for (final h in historial) {
      final porDeuda = porAnioYDeuda.putIfAbsent(h.fecha.year, () => {});
      final actual = porDeuda[h.deuda];
      if (actual == null || h.fecha.isAfter(actual.fecha)) {
        porDeuda[h.deuda] = h;
      }
    }
    final anios = porAnioYDeuda.keys.toList()..sort();
    return [
      for (final a in anios)
        (a, porAnioYDeuda[a]!.values.fold(0.0, (s, h) => s + h.saldo)),
    ];
  }

  // ---------- Plan ----------

  int accionesHechas() => plan.where((p) => p.hecho).length;

  @override
  List<Object?> get props =>
      [flujo, deudas, plan, gastos, presupuesto, pagos, historial];
}
