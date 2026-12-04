import '../datasources/google_auth_datasource.dart';

class UsuarioApp {
  const UsuarioApp({required this.email, this.nombre, this.foto});
  final String email;
  final String? nombre;
  final String? foto;
}

class AuthRepository {
  AuthRepository(this._google);

  final GoogleAuthDataSource _google;

  GoogleAuthDataSource get google => _google;

  bool get permiteIniciarSesion => _google.permiteIniciarSesion;

  Future<UsuarioApp?> sesionActual() async {
    final c = await _google.sesionSilenciosa();
    return c == null ? null : _mapear(c.email, c.displayName, c.photoUrl);
  }

  Future<UsuarioApp> iniciarSesion() async {
    final c = await _google.iniciarSesion();
    return _mapear(c.email, c.displayName, c.photoUrl);
  }

  Future<void> cerrarSesion() => _google.cerrarSesion();

  UsuarioApp _mapear(String email, String? nombre, String? foto) =>
      UsuarioApp(email: email, nombre: nombre, foto: foto);
}
