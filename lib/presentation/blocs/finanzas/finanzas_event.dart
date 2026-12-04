part of 'finanzas_bloc.dart';

sealed class FinanzasEvent extends Equatable {
  const FinanzasEvent();
  @override
  List<Object?> get props => [];
}

/// Carga desde Drive. Con [interactivo] pide permiso de Drive si falta.
class FinanzasCargadas extends FinanzasEvent {
  const FinanzasCargadas({this.interactivo = false});
  final bool interactivo;
  @override
  List<Object?> get props => [interactivo];
}

class MesCambiado extends FinanzasEvent {
  const MesCambiado(this.mes);
  final DateTime mes;
  @override
  List<Object?> get props => [mes];
}

class EscenarioCambiado extends FinanzasEvent {
  const EscenarioCambiado(this.escenario);
  final Escenario escenario;
  @override
  List<Object?> get props => [escenario];
}

class GastoAgregado extends FinanzasEvent {
  const GastoAgregado(this.gasto);
  final Gasto gasto;
  @override
  List<Object?> get props => [gasto];
}

class GastoEliminado extends FinanzasEvent {
  const GastoEliminado(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class PagoAgregado extends FinanzasEvent {
  const PagoAgregado(this.pago);
  final Pago pago;
  @override
  List<Object?> get props => [pago];
}

class PagoEliminado extends FinanzasEvent {
  const PagoEliminado(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class AccionMarcada extends FinanzasEvent {
  const AccionMarcada(this.accion, this.hecho);
  final String accion;
  final bool hecho;
  @override
  List<Object?> get props => [accion, hecho];
}

class DeudaActualizada extends FinanzasEvent {
  const DeudaActualizada(this.deuda, this.entrada);
  final Deuda deuda;
  final HistorialDeudaEntry entrada;
  @override
  List<Object?> get props => [deuda, entrada];
}

class MensajeLeido extends FinanzasEvent {
  const MensajeLeido();
}

class FinanzasReiniciadas extends FinanzasEvent {
  const FinanzasReiniciadas();
}
