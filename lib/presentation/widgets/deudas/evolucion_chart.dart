import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/finanzas_data.dart';

/// Evolución del saldo de una deuda mes a mes.
class EvolucionChart extends StatelessWidget {
  const EvolucionChart({super.key, required this.historial});

  final List<HistorialDeudaEntry> historial;

  @override
  Widget build(BuildContext context) {
    if (historial.length < 2) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text('Sube el estado de cuenta un par de meses más para ver '
            'la evolución.'),
      );
    }

    final puntos = [
      for (var i = 0; i < historial.length; i++)
        FlSpot(i.toDouble(), historial[i].saldo),
    ];
    final maxSaldo = historial.map((h) => h.saldo).reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxSaldo * 1.15,
          gridData: const FlGridData(drawVerticalLine: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                getTitlesWidget: (v, meta) => Text(
                  Fmt.soles(v).replaceAll('S/ ', ''),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (v, meta) {
                  final i = v.round();
                  if (i < 0 || i >= historial.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      Fmt.fechaCorta(historial[i].fecha),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: puntos,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
