/// Configuración general de la app.
class AppConfig {
  AppConfig._();

  /// Client ID de tipo "Aplicación web" creado en Google Cloud Console.
  /// En Android, google_sign_in lo necesita como `serverClientId`.
  /// Pégalo aquí (termina en `.apps.googleusercontent.com`).
  static const String serverClientId =
      '53822583968-u50p9je35jq9q8jbb0lslbf3pq3o7mcf.apps.googleusercontent.com';

  /// Client ID de tipo iOS (solo si compilas para iPhone). En Android déjalo vacío.
  static const String iosClientId = '';

  /// Nombre del archivo en Google Drive que funciona como base de datos.
  static const String nombreArchivo = 'Finanzas_Jeff.xlsx';

  /// Plantilla que se sube a Drive la primera vez.
  static const String plantillaAsset = 'assets/Finanzas_Jeff.xlsx';

  static const String xlsxMime =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

  /// Métodos de pago disponibles al registrar un gasto.
  static const List<String> metodosPago = [
    'Débito',
    'Efectivo',
    'Yape/Plin',
    'Tarjeta Visa',
    'Tarjeta Platinum',
  ];

  static bool esTarjetaCredito(String metodo) => metodo.startsWith('Tarjeta');
}
