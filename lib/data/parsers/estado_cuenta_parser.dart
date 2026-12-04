import 'estado_cuenta_extraido.dart';

/// Extrae datos de deuda a partir del texto plano de un estado de cuenta.
/// Los valores son sugerencias: el usuario los revisa antes de guardar.
class EstadoCuentaParser {
  static EstadoCuentaExtraido parse(Banco banco, String texto) {
    switch (banco) {
      case Banco.sip:
        return _parseSip(texto);
      case Banco.interbank:
        return _parseInterbank(texto);
      case Banco.bcp:
        return _parseBcp(texto);
    }
  }

  // ---------- SIP (tarjeta revolvente) ----------

  static EstadoCuentaExtraido _parseSip(String texto) {
    return EstadoCuentaExtraido(
      banco: Banco.sip,
      nombreSugerido: 'SIP',
      tipoSugerido: 'Tarjeta',
      saldo: _montoCercaDe(texto, ['DEUDA TOTAL']),
      tea: _porcentajeCercaDe(texto, ['Tasa efectiva anual', 'TEA']),
      cuota: _montoCercaDe(texto, ['PAGO DEL MES']),
      fechaPago: _fechaCercaDe(
          texto, ['FECHA LÍMITE DE PAGO', 'FECHA LIMITE DE PAGO']),
      lineaCredito: _montoCercaDe(texto, ['APROBADO']),
    );
  }

  // ---------- Interbank (tarjeta revolvente) ----------

  static EstadoCuentaExtraido _parseInterbank(String texto) {
    return EstadoCuentaExtraido(
      banco: Banco.interbank,
      nombreSugerido: 'Interbank',
      tipoSugerido: 'Tarjeta',
      saldo: _montoCercaDe(texto, ['Deuda Total es', 'Deuda Total']),
      tea: _porcentajeCercaDe(texto, ['TEA de Consumos']),
      cuota: _montoCercaDe(texto, ['Pago del mes']),
      fechaPago: _fechaCercaDe(
          texto, ['Último día de pago', 'Ultimo día de pago']),
      lineaCredito:
          _montoCercaDe(texto, ['Línea de Crédito es de', 'Línea de Crédito']),
    );
  }

  // ---------- BCP (préstamo a cuotas) ----------

  static EstadoCuentaExtraido _parseBcp(String texto) {
    return EstadoCuentaExtraido(
      banco: Banco.bcp,
      nombreSugerido: 'BCP',
      tipoSugerido: 'Préstamo',
      saldo: _montoCercaDe(texto, ['Saldo de capital']),
      tea: _porcentajeCercaDe(texto, ['Compensatoria']),
      cuota: _montoCercaDe(texto, ['Total cuota del mes']),
      cuotasRestantes: _enteroCercaDe(texto, ['Cuotas por pagar']),
      fechaPago: _fechaCercaDe(
          texto, ['Último día de pago', 'Ultimo día de pago']),
    );
  }

  // ---------- Helpers de regex ----------

  /// Busca un monto ("1,234.56") dentro de los [ventana] caracteres
  /// siguientes a la primera etiqueta de [etiquetas] que aparezca.
  static double? _montoCercaDe(
    String texto,
    List<String> etiquetas, {
    int ventana = 80,
  }) {
    final pos = _posicionEtiqueta(texto, etiquetas);
    if (pos == null) return null;
    final trozo = texto.substring(pos, (pos + ventana).clamp(0, texto.length));
    final m = RegExp(r'(\d{1,3}(?:[.,]\d{3})*[.,]\d{2})').firstMatch(trozo);
    if (m == null) return null;
    return _aDouble(m.group(1)!);
  }

  static double? _porcentajeCercaDe(
    String texto,
    List<String> etiquetas, {
    int ventana = 80,
  }) {
    final pos = _posicionEtiqueta(texto, etiquetas);
    if (pos == null) return null;
    final trozo = texto.substring(pos, (pos + ventana).clamp(0, texto.length));
    final m = RegExp(r'(\d{1,3}[.,]\d{1,2})\s*%').firstMatch(trozo);
    if (m == null) return null;
    final valor = _aDouble(m.group(1)!);
    return valor == null ? null : valor / 100;
  }

  static DateTime? _fechaCercaDe(
    String texto,
    List<String> etiquetas, {
    int ventana = 80,
  }) {
    final pos = _posicionEtiqueta(texto, etiquetas);
    if (pos == null) return null;
    final trozo = texto.substring(pos, (pos + ventana).clamp(0, texto.length));
    final m =
        RegExp(r'(\d{1,2})[/\-](\d{1,2})[/\-](\d{2,4})').firstMatch(trozo);
    if (m == null) return null;
    final dia = int.parse(m.group(1)!);
    final mes = int.parse(m.group(2)!);
    var anio = int.parse(m.group(3)!);
    if (anio < 100) anio += 2000;
    try {
      return DateTime(anio, mes, dia);
    } catch (_) {
      return null;
    }
  }

  static int? _enteroCercaDe(
    String texto,
    List<String> etiquetas, {
    int ventana = 60,
  }) {
    final pos = _posicionEtiqueta(texto, etiquetas);
    if (pos == null) return null;
    final trozo = texto.substring(pos, (pos + ventana).clamp(0, texto.length));
    final m = RegExp(r'(\d{1,3})').firstMatch(trozo);
    if (m == null) return null;
    return int.tryParse(m.group(1)!);
  }

  static int? _posicionEtiqueta(String texto, List<String> etiquetas) {
    final enMinusculas = texto.toLowerCase();
    for (final etiqueta in etiquetas) {
      final i = enMinusculas.indexOf(etiqueta.toLowerCase());
      if (i != -1) return i + etiqueta.length;
    }
    return null;
  }

  static double? _aDouble(String texto) {
    // Formatos "1,234.56" (coma de miles) o "1.234,56" (punto de miles).
    var limpio = texto.trim();
    if (limpio.contains(',') && limpio.contains('.')) {
      if (limpio.lastIndexOf(',') > limpio.lastIndexOf('.')) {
        limpio = limpio.replaceAll('.', '').replaceAll(',', '.');
      } else {
        limpio = limpio.replaceAll(',', '');
      }
    } else if (limpio.contains(',')) {
      limpio = limpio.replaceAll(',', '.');
    }
    return double.tryParse(limpio);
  }
}
