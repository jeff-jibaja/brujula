part of 'finanzas_bloc.dart';

enum FinanzasStatus { inicial, cargando, listo, necesitaPermiso, error }

class FinanzasState extends Equatable {
  FinanzasState({
    this.status = FinanzasStatus.inicial,
    this.data = const FinanzasData(),
    DateTime? mes,
    this.escenario = Escenario.actual,
    this.guardando = false,
    this.desdeCache = false,
    this.actualizado,
    this.mensaje,
    this.mensajeEsError = false,
  }) : mes = mes ?? DateTime(DateTime.now().year, DateTime.now().month);

  final FinanzasStatus status;
  final FinanzasData data;

  /// Primer día del mes que se está viendo.
  final DateTime mes;
  final Escenario escenario;

  /// Hay un cambio subiéndose a Drive.
  final bool guardando;

  /// Los datos vienen de la copia local (sin conexión).
  final bool desdeCache;
  final DateTime? actualizado;

  /// Mensaje para mostrar una sola vez (SnackBar).
  final String? mensaje;
  final bool mensajeEsError;

  FinanzasState copyWith({
    FinanzasStatus? status,
    FinanzasData? data,
    DateTime? mes,
    Escenario? escenario,
    bool? guardando,
    bool? desdeCache,
    DateTime? actualizado,
    String? mensaje,
    bool mensajeEsError = false,
  }) =>
      FinanzasState(
        status: status ?? this.status,
        data: data ?? this.data,
        mes: mes ?? this.mes,
        escenario: escenario ?? this.escenario,
        guardando: guardando ?? this.guardando,
        desdeCache: desdeCache ?? this.desdeCache,
        actualizado: actualizado ?? this.actualizado,
        mensaje: mensaje,
        mensajeEsError: mensajeEsError,
      );

  @override
  List<Object?> get props => [
        status,
        data,
        mes,
        escenario,
        guardando,
        desdeCache,
        actualizado,
        mensaje,
        mensajeEsError,
      ];
}
