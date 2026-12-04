/// Bancos/entidades soportados para el parseo de estados de cuenta.
enum Banco { bcp, interbank, sip }

/// Resultado del parseo de un estado de cuenta: valores sugeridos para que
/// el usuario los revise/corrija antes de guardar.
class EstadoCuentaExtraido {
  const EstadoCuentaExtraido({
    required this.banco,
    required this.nombreSugerido,
    required this.tipoSugerido,
    this.saldo,
    this.tea,
    this.cuota,
    this.cuotasRestantes,
    this.fechaPago,
    this.lineaCredito,
  });

  final Banco banco;
  final String nombreSugerido;

  /// 'Tarjeta' o 'Préstamo'.
  final String tipoSugerido;

  final double? saldo;

  /// Como fracción: 0.6478 = 64.78 %.
  final double? tea;
  final double? cuota;
  final int? cuotasRestantes;
  final DateTime? fechaPago;
  final double? lineaCredito;
}
