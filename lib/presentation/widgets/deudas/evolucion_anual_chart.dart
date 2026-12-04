import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Deuda total (todas las deudas sumadas) al cierre de cada año.
class EvolucionAnualChart extends StatelessWidget {
  const EvolucionAnualChart({super.key, required this.porAnio});

  final List<(int anio, double total)> porAnio;

  @override
  Widget build(BuildContext context) {
    if (porAnio.length < 2) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text('Necesitas estados de cuenta de al menos dos años '
            'distintos para ver la evolución anual.'),
      );
    }

    final maxTotal = porAnio.map((e) => e.$2).reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: maxTotal * 1.15,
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
                  if (i < 0 || i >= porAnio.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${porAnio[i].$1}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            for (var i = 0; i < porAnio.length; i++)
              BarChartGroupData(x: i, barRods: [
                BarChartRodData(
                  toY: porAnio[i].$2,
                  color: Theme.of(context).colorScheme.primary,
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
              ]),
          ],
        ),
      ),
    );
  }
}
