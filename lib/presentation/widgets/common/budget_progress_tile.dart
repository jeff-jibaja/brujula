import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// Barra de avance: cuánto llevas gastado contra el límite.
class BudgetProgressTile extends StatelessWidget {
  const BudgetProgressTile({
    super.key,
    required this.titulo,
    required this.usado,
    required this.limite,
    this.icono,
  });

  final String titulo;
  final double usado;
  final double limite;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final sinLimite = limite <= 0;
    final fraccion = sinLimite ? (usado > 0 ? 1.0 : 0.0) : usado / limite;
    final color = fraccion >= 1
        ? AppTheme.negativo
        : fraccion >= 0.8
            ? AppTheme.advertencia
            : tema.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icono != null) ...[
                Icon(icono, size: 18, color: tema.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(titulo, style: tema.textTheme.bodyLarge)),
              Text(
                sinLimite
                    ? Fmt.soles(usado)
                    : '${Fmt.soles(usado)} / ${Fmt.soles(limite)}',
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: fraccion >= 1 ? AppTheme.negativo : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fraccion.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: tema.colorScheme.surfaceContainerHighest,
            ),
          ),
          if (!sinLimite && usado > limite)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Te pasaste por ${Fmt.soles(usado - limite)}',
                style: tema.textTheme.bodySmall
                    ?.copyWith(color: AppTheme.negativo),
              ),
            ),
        ],
      ),
    );
  }
}
