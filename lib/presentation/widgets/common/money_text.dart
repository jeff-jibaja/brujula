import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// Monto en soles. Con [colorPorSigno] se pinta verde o rojo.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.valor, {
    super.key,
    this.style,
    this.colorPorSigno = false,
    this.mostrarSigno = false,
  });

  final double valor;
  final TextStyle? style;
  final bool colorPorSigno;
  final bool mostrarSigno;

  @override
  Widget build(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyLarge;
    Color? color = base?.color;
    if (colorPorSigno) {
      color = valor < 0 ? AppTheme.negativo : AppTheme.positivo;
    }
    final signo = mostrarSigno && valor > 0 ? '+' : '';
    return Text(
      '$signo${Fmt.soles(valor)}',
      style: base?.copyWith(
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
