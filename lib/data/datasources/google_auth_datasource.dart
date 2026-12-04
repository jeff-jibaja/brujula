import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart' as gauth;
import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';

/// El usuario todavía no dio permiso para usar su Drive.
class PermisoDriveRequerido implements Exception {
  const PermisoDriveRequerido();
  @override
  String toString() => 'Falta el permiso para usar Google Drive.';
}

class SinSesion implements Exception {
  const SinSesion();
  @override
  String toString() => 'No has iniciado sesión con Google.';
}

/// Inicio de sesión con Google (google_sign_in 7.x) y cliente HTTP para Drive.
class GoogleAuthDataSource {
  GoogleAuthDataSource({GoogleSignIn? signIn})
      : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  GoogleSignInAccount? _usuario;
  Future<void>? _inicializacion;

  /// drive.file: la app solo ve los archivos que ella misma creó en tu Drive.
  static const List<String> scopes = [drive.DriveApi.driveFileScope];

  GoogleSignInAccount? get usuario => _usuario;

  Future<void> _inicializar() {
    return _inicializacion ??= _signIn.initialize(
      clientId: AppConfig.iosClientId.isEmpty ? null : AppConfig.iosClientId,
      serverClientId:
          AppConfig.serverClientId.isEmpty ? null : AppConfig.serverClientId,
    );
  }

  /// Intenta recuperar la sesión sin mostrar nada.
  Future<GoogleSignInAccount?> sesionSilenciosa() async {
    await _inicializar();
    try {
      _usuario = await _signIn.attemptLightweightAuthentication();
      debugPrint('[Auth] sesión silenciosa: '
          '${_usuario == null ? "sin cuenta guardada" : _usuario!.email}');
    } catch (e, st) {
      debugPrint('[Auth] sesión silenciosa falló: $e');
      debugPrint(st.toString());
      rethrow;
    }
    return _usuario;
  }

  bool get permiteIniciarSesion => _signIn.supportsAuthenticate();

  /// Abre la ventana de Google.
  Future<GoogleSignInAccount> iniciarSesion() async {
    await _inicializar();
    final cuenta = await _signIn.authenticate(scopeHint: scopes);
    _usuario = cuenta;
    return cuenta;
  }

  Future<void> cerrarSesion() async {
    await _inicializar();
    await _signIn.signOut();
    _usuario = null;
  }

  /// Cliente de Drive listo para usar. Con [interactivo] pide el permiso
  /// si aún no lo diste (debe llamarse desde un toque del usuario).
  Future<drive.DriveApi> driveApi({bool interactivo = false}) async {
    final cuenta = _usuario;
    if (cuenta == null) throw const SinSesion();

    var autorizacion =
        await cuenta.authorizationClient.authorizationForScopes(scopes);
    if (autorizacion == null) {
      if (!interactivo) throw const PermisoDriveRequerido();
      autorizacion = await cuenta.authorizationClient.authorizeScopes(scopes);
    }

    final credenciales = gauth.AccessCredentials(
      gauth.AccessToken(
        'Bearer',
        autorizacion.accessToken,
        // Los tokens duran ~1 h; pedimos uno nuevo en cada operación.
        DateTime.now().toUtc().add(const Duration(minutes: 50)),
      ),
      null,
      scopes,
    );
    return drive.DriveApi(gauth.authenticatedClient(http.Client(), credenciales));
  }
}
