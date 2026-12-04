import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/datasources/google_auth_datasource.dart';
import '../../../data/models/finanzas_data.dart';
import '../../../data/repositories/finanzas_repository.dart';

part 'finanzas_event.dart';
part 'finanzas_state.dart';

class FinanzasBloc extends Bloc<FinanzasEvent, FinanzasState> {
  FinanzasBloc(this._repo) : super(FinanzasState()) {
    on<FinanzasCargadas>(_alCargar);
    on<MesCambiado>((e, emit) => emit(state.copyWith(
        mes: DateTime(e.mes.year, e.mes.month))));
    on<EscenarioCambiado>(
        (e, emit) => emit(state.copyWith(escenario: e.escenario)));
    on<MensajeLeido>((e, emit) => emit(state.copyWith()));
    on<FinanzasReiniciadas>(_alReiniciar);

    on<GastoAgregado>((e, emit) => _guardar(
          emit,
          () => _repo.agregarGasto(e.gasto),
          'Gasto guardado en tu Excel',
        ));
    on<GastoEliminado>((e, emit) => _guardar(
          emit,
          () => _repo.eliminarGasto(e.id),
          'Gasto eliminado',
        ));
    on<PagoAgregado>((e, emit) => _guardar(
          emit,
          () => _repo.agregarPago(e.pago),
          'Pago registrado',
        ));
    on<PagoEliminado>((e, emit) => _guardar(
          emit,
          () => _repo.eliminarPago(e.id),
          'Pago eliminado',
        ));
    on<AccionMarcada>((e, emit) => _guardar(
          emit,
          () => _repo.marcarAccion(e.accion, e.hecho),
          e.hecho ? '¡Bien! Acción completada' : 'Acción marcada como pendiente',
        ));
    on<DeudaActualizada>((e, emit) => _guardar(
          emit,
          () => _repo.actualizarDeuda(e.deuda, e.entrada),
          'Deuda actualizada',
        ));
  }

  final FinanzasRepository _repo;

  Future<void> _alCargar(
      FinanzasCargadas e, Emitter<FinanzasState> emit) async {
    final primeraVez = state.status == FinanzasStatus.inicial ||
        state.status == FinanzasStatus.necesitaPermiso ||
        state.status == FinanzasStatus.error;
    emit(state.copyWith(
      status: primeraVez ? FinanzasStatus.cargando : state.status,
      guardando: !primeraVez,
    ));
    try {
      final r = await _repo.cargar(interactivo: e.interactivo);
      emit(state.copyWith(
        status: FinanzasStatus.listo,
        data: r.data,
        desdeCache: r.desdeCache,
        actualizado: r.actualizado,
        guardando: false,
        mensaje: r.desdeCache
            ? 'Sin conexión con Drive: mostrando tu última copia'
            : null,
        mensajeEsError: r.desdeCache,
      ));
    } on PermisoDriveRequerido {
      emit(state.copyWith(
          status: FinanzasStatus.necesitaPermiso, guardando: false));
    } catch (err) {
      emit(state.copyWith(
        status: primeraVez ? FinanzasStatus.error : state.status,
        guardando: false,
        mensaje: 'No se pudo leer tu Excel de Drive: $err',
        mensajeEsError: true,
      ));
    }
  }

  Future<void> _guardar(
    Emitter<FinanzasState> emit,
    Future<FinanzasData> Function() operacion,
    String exito,
  ) async {
    emit(state.copyWith(guardando: true));
    try {
      final data = await operacion();
      emit(state.copyWith(
        data: data,
        guardando: false,
        desdeCache: false,
        actualizado: DateTime.now(),
        mensaje: exito,
      ));
    } catch (err) {
      emit(state.copyWith(
        guardando: false,
        mensaje: 'No se guardó el cambio: $err',
        mensajeEsError: true,
      ));
    }
  }

  Future<void> _alReiniciar(
      FinanzasReiniciadas e, Emitter<FinanzasState> emit) async {
    await _repo.limpiar();
    emit(FinanzasState());
  }
}
