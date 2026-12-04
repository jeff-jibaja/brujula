import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// Título de sección con acción opcional a la derecha.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.titulo, {super.key, this.accion});

  final String titulo;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(titulo,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          if (accion != null) accion!,
        ],
      ),
    );
  }
}

/// Pantalla vacía con mensaje y botón opcional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icono,
    required this.titulo,
    this.mensaje,
    this.accion,
  });

  final IconData icono;
  final String titulo;
  final String? mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: tema.colorScheme.outline),
            const SizedBox(height: 12),
            Text(titulo,
                textAlign: TextAlign.center, style: tema.textTheme.titleMedium),
            if (mensaje != null) ...[
              const SizedBox(height: 6),
              Text(mensaje!,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodyMedium
                      ?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
            ],
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      ),
    );
  }
}

enum TipoAviso { info, advertencia, error }

/// Aviso con fondo de color: "Este mes cargaste S/ X a tarjetas".
class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    required this.mensaje,
    this.tipo = TipoAviso.advertencia,
    this.icono,
  });

  final String mensaje;
  final TipoAviso tipo;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final color = switch (tipo) {
      TipoAviso.info => Theme.of(context).colorScheme.primary,
      TipoAviso.advertencia => AppTheme.advertencia,
      TipoAviso.error => AppTheme.negativo,
    };
    final iconoFinal = icono ??
        switch (tipo) {
          TipoAviso.info => Icons.info_outline,
          TipoAviso.advertencia => Icons.warning_amber_rounded,
          TipoAviso.error => Icons.error_outline,
        };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconoFinal, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(mensaje)),
        ],
      ),
    );
  }
}

/// Franja que indica si los datos están sincronizados con Drive.
class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({
    super.key,
    required this.guardando,
    required this.desdeCache,
    this.actualizado,
  });

  final bool guardando;
  final bool desdeCache;
  final DateTime? actualizado;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final String texto;
    final IconData icono;
    if (guardando) {
      texto = 'Sincronizando con Drive…';
      icono = Icons.cloud_sync_outlined;
    } else if (desdeCache) {
      texto = 'Sin conexión: copia del '
          '${actualizado == null ? '—' : '${Fmt.fechaCorta(actualizado!)} ${Fmt.hora(actualizado!)}'}';
      icono = Icons.cloud_off_outlined;
    } else {
      texto = actualizado == null
          ? 'Datos de tu Excel en Drive'
          : 'Actualizado ${Fmt.hora(actualizado!)}';
      icono = Icons.cloud_done_outlined;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (guardando)
          const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2))
        else
          Icon(icono, size: 16, color: tema.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(texto,
            style: tema.textTheme.bodySmall
                ?.copyWith(color: tema.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Diálogo de confirmación reutilizable. Devuelve true si el usuario acepta.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String aceptar = 'Eliminar',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true), child: Text(aceptar)),
      ],
    ),
  );
  return r ?? false;
}
