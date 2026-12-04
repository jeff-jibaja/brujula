import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/finanzas_data.dart';
import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/money_text.dart';
import '../widgets/common/month_selector.dart';
import '../widgets/gastos/gasto_widgets.dart';

class GastosPage extends StatelessWidget {
  const GastosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinanzasBloc, FinanzasState>(
      builder: (context, s) {
        final bloc = context.read<FinanzasBloc>();
        final gastos = s.data.gastosDelMes(s.mes);
        final porDia = <DateTime, List<Gasto>>{};
        for (final g in gastos) {
          porDia.putIfAbsent(g.fecha, () => []).add(g);
        }
        final tema = Theme.of(context);

        return Column(
          children: [
            MonthSelector(mes: s.mes, onChanged: (m) => bloc.add(MesCambiado(m))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text('Total del mes', style: tema.textTheme.titleSmall),
                  const Spacer(),
                  MoneyText(s.data.totalGastado(s.mes),
                      style: tema.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: gastos.isEmpty
                  ? const EmptyState(
                      icono: Icons.receipt_long_outlined,
                      titulo: 'Sin gastos este mes',
                      mensaje: 'Toca "+ Gasto" para registrar el primero.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [
                        for (final dia in porDia.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Row(
                              children: [
                                Text(Fmt.fechaLarga(dia.key),
                                    style: tema.textTheme.labelLarge),
                                const Spacer(),
                                MoneyText(
                                  dia.value.fold<double>(0, (a, g) => a + g.monto),
                                  style: tema.textTheme.labelLarge,
                                ),
                              ],
                            ),
                          ),
                          for (final g in dia.value)
                            GastoTile(
                              gasto: g,
                              onEliminar: () => bloc.add(GastoEliminado(g.id)),
                            ),
                        ],
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Mantén presionado un gasto para eliminarlo.',
                            textAlign: TextAlign.center,
                            style: tema.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
