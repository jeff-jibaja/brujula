import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// "‹ Diciembre 2026 ›"
class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key, required this.mes, required this.onChanged});

  final DateTime mes;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    final esMesActual = mes.year == hoy.year && mes.month == hoy.month;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Mes anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onChanged(DateTime(mes.year, mes.month - 1)),
        ),
        Text(Fmt.mes(mes), style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: 'Mes siguiente',
          icon: const Icon(Icons.chevron_right),
          onPressed: esMesActual
              ? null
              : () => onChanged(DateTime(mes.year, mes.month + 1)),
        ),
      ],
    );
  }
}
