import 'package:flutter/material.dart';

import 'money_text.dart';

/// Tarjeta con una cifra principal: "Te queda", "Gastado", etc.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.titulo,
    required this.monto,
    this.subtitulo,
    this.icono,
    this.colorPorSigno = false,
    this.destacado = false,
    this.onTap,
  });

  final String titulo;
  final double monto;
  final String? subtitulo;
  final IconData? icono;
  final bool colorPorSigno;
  final bool destacado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final fondo = destacado ? tema.colorScheme.primaryContainer : null;
    return Card(
      color: fondo,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icono != null) ...[
                    Icon(icono, size: 18, color: tema.colorScheme.primary),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(titulo,
                        style: tema.textTheme.labelLarge,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: MoneyText(
                  monto,
                  colorPorSigno: colorPorSigno,
                  style: (destacado
                          ? tema.textTheme.headlineMedium
                          : tema.textTheme.titleLarge)
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (subtitulo != null) ...[
                const SizedBox(height: 4),
                Text(subtitulo!,
                    style: tema.textTheme.bodySmall
                        ?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
