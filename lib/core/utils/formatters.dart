import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  // En Perú se usa coma para miles y punto para decimales (S/ 6,900.00),
  // igual que en_US; por eso los números usan ese formato.
  static final NumberFormat _soles =
      NumberFormat.currency(locale: 'en_US', symbol: 'S/ ', decimalDigits: 2);
  static final NumberFormat _pct =
      NumberFormat.decimalPercentPattern(locale: 'en_US', decimalDigits: 2);

  static String soles(num valor) => _soles.format(valor);

  static String porcentaje(num fraccion) => _pct.format(fraccion);

  /// Fecha como se guarda en el Excel: AAAA-MM-DD.
  static String fechaIso(DateTime f) => DateFormat('yyyy-MM-dd', 'en_US').format(f);

  static String fechaCorta(DateTime f) => DateFormat('d MMM', 'es').format(f);

  static String fechaLarga(DateTime f) =>
      DateFormat("EEEE d 'de' MMMM", 'es').format(f);

  static String mes(DateTime f) {
    final t = DateFormat('MMMM yyyy', 'es').format(f);
    return t[0].toUpperCase() + t.substring(1);
  }

  static String hora(DateTime f) => DateFormat('HH:mm', 'es').format(f);
}
