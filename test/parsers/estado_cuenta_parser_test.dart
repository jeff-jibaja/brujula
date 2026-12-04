import 'package:finanzas_jeff/data/parsers/estado_cuenta_extraido.dart';
import 'package:finanzas_jeff/data/parsers/estado_cuenta_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EstadoCuentaParser', () {
    test('SIP: saca saldo, pago del mes, TEA, fecha y línea de crédito', () {
      const texto = '''
ESTADO DE CUENTA SIP
PAGO DEL MES S/ 350.00
PAGO MÍNIMO S/ 120.00
DEUDA TOTAL S/ 4,500.00
FECHA LÍMITE DE PAGO 15/01/2026
LINEA DE CREDITO APROBADO S/ 6,000.00 UTILIZADA S/ 4,500.00 DISPONIBLE S/ 1,500.00
Tasa efectiva anual (TEA) de compras 109.50%
''';

      final r = EstadoCuentaParser.parse(Banco.sip, texto);

      expect(r.banco, Banco.sip);
      expect(r.tipoSugerido, 'Tarjeta');
      expect(r.saldo, 4500.0);
      expect(r.cuota, 350.0);
      expect(r.tea, closeTo(1.095, 0.0001));
      expect(r.fechaPago, DateTime(2026, 1, 15));
      expect(r.lineaCredito, 6000.0);
    });

    test('Interbank: saca saldo, pago del mes, TEA, fecha y línea de crédito',
        () {
      const texto = '''
RESUMEN DE CUENTA INTERBANK
Línea de Crédito es de S/ 8,000.00
Saldo disponible S/ 3,200.00
La Deuda Total es de S/ 4,800.00
Último día de pago 20/01/2026
Pago del mes S/ 400.00
Pago mínimo S/ 150.00
TEA de Consumos 85.20%
TEA Sobregiro 120.00%
Interés moratorio 5.00%
''';

      final r = EstadoCuentaParser.parse(Banco.interbank, texto);

      expect(r.banco, Banco.interbank);
      expect(r.tipoSugerido, 'Tarjeta');
      expect(r.saldo, 4800.0);
      expect(r.cuota, 400.0);
      expect(r.tea, closeTo(0.852, 0.0001));
      expect(r.fechaPago, DateTime(2026, 1, 20));
      expect(r.lineaCredito, 8000.0);
    });

    test('BCP: saca saldo de capital, cuota, TEA, cuotas restantes y fecha',
        () {
      const texto = '''
CRONOGRAMA DE PAGOS BCP
Monto del crédito S/ 15,000.00
Saldo de capital S/ 9,500.00
Cuotas pagadas 10
Cuotas por pagar 26
Tasa compensatoria (TEA) 32.90%
Total cuota del mes S/ 620.00
Último día de pago 05/01/2026
''';

      final r = EstadoCuentaParser.parse(Banco.bcp, texto);

      expect(r.banco, Banco.bcp);
      expect(r.tipoSugerido, 'Préstamo');
      expect(r.saldo, 9500.0);
      expect(r.cuota, 620.0);
      expect(r.tea, closeTo(0.329, 0.0001));
      expect(r.cuotasRestantes, 26);
      expect(r.fechaPago, DateTime(2026, 1, 5));
    });
  });
}
