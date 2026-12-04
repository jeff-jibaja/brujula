import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/auth_repository.dart';

// ---------------- Eventos ----------------

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthIniciado extends AuthEvent {
  const AuthIniciado();
}

class AuthLoginSolicitado extends AuthEvent {
  const AuthLoginSolicitado();
}

class AuthLogoutSolicitado extends AuthEvent {
  const AuthLogoutSolicitado();
}

// ---------------- Estado ----------------

enum AuthStatus { desconocido, verificando, autenticado, noAutenticado }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.desconocido,
    this.usuario,
    this.error,
  });

  final AuthStatus status;
  final UsuarioApp? usuario;
  final String? error;

  AuthState copyWith({
    AuthStatus? status,
    UsuarioApp? usuario,
    String? error,
    bool limpiarUsuario = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        usuario: limpiarUsuario ? null : (usuario ?? this.usuario),
        error: error,
      );

  @override
  List<Object?> get props => [status, usuario?.email, error];
}

// ---------------- Bloc ----------------

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState()) {
    on<AuthIniciado>(_alIniciar);
    on<AuthLoginSolicitado>(_alLogin);
    on<AuthLogoutSolicitado>(_alLogout);
  }

  final AuthRepository _repo;

  bool get permiteIniciarSesion => _repo.permiteIniciarSesion;

  Future<void> _alIniciar(AuthIniciado e, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.verificando));
    try {
      final u = await _repo.sesionActual();
      emit(u == null
          ? state.copyWith(status: AuthStatus.noAutenticado, limpiarUsuario: true)
          : state.copyWith(status: AuthStatus.autenticado, usuario: u));
    } catch (e, st) {
      debugPrint('[Auth] AuthIniciado falló: $e');
      debugPrint(st.toString());
      emit(state.copyWith(status: AuthStatus.noAutenticado, limpiarUsuario: true));
    }
  }

  Future<void> _alLogin(AuthLoginSolicitado e, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.verificando));
    try {
      final u = await _repo.iniciarSesion();
      emit(state.copyWith(status: AuthStatus.autenticado, usuario: u));
    } catch (err) {
      emit(state.copyWith(
        status: AuthStatus.noAutenticado,
        limpiarUsuario: true,
        error: 'No se pudo iniciar sesión: $err',
      ));
    }
  }

  Future<void> _alLogout(AuthLogoutSolicitado e, Emitter<AuthState> emit) async {
    await _repo.cerrarSesion();
    emit(const AuthState(status: AuthStatus.noAutenticado));
  }
}
