import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/finanzas_data.dart';
import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/budget_progress_tile.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/money_text.dart';
import '../widgets/common/month_selector.dart';
import '../widgets/common/summary_card.dart';
import '../widgets/gastos/gasto_widgets.dart';

class ResumenPage extends StatelessWidget {
  const ResumenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinanzasBloc, FinanzasState>(
      builder: (context, s) {
        final bloc = context.read<FinanzasBloc>();
        final d = s.data;
        final disponible = d.disponibleParaGastos(s.escenario);
        final gastado = d.totalGastado(s.mes);
        final teQueda = disponible - gastado;
        final conTarjeta = d.totalConTarjeta(s.mes);
        final porCategoria = d.gastadoPorCategoria(s.mes);

        return RefreshIndicator(
          onRefresh: () async {
            bloc.add(const FinanzasCargadas());
            await bloc.stream
                .firstWhere((x) => !x.guardando)
                .timeout(const Duration(seconds: 30), onTimeout: () => s);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              SyncStatusBar(
                guardando: s.guardando,
                desdeCache: s.desdeCache,
                actualizado: s.actualizado,
              ),
              MonthSelector(mes: s.mes, onChanged: (m) => bloc.add(MesCambiado(m))),
              SummaryCard(
                titulo: 'Te queda este mes',
                monto: teQueda,
                icono: Icons.account_balance_wallet_outlined,
                colorPorSigno: true,
                destacado: true,
                subtitulo: 'Ingreso − pagos fijos − gastos registrados '
                    '(escenario ${s.escenario.etiqueta.toLowerCase()})',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      titulo: 'Gastado',
                      monto: gastado,
                      icono: Icons.shopping_bag_outlined,
                      subtitulo: '${d.gastosDelMes(s.mes).length} gastos',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryCard(
                      titulo: 'Para gastos',
                      monto: disponible,
                      icono: Icons.payments_outlined,
                      colorPorSigno: disponible < 0,
                      subtitulo: 'después de pagos fijos',
                    ),
                  ),
                ],
              ),
              if (disponible < 0) ...[
                const SizedBox(height: 12),
                AlertBanner(
                  tipo: TipoAviso.error,
                  mensaje: 'Tus pagos fijos superan tu ingreso por '
                      '${Fmt.soles(-disponible)}. Revisa el Plan para '
                      'reducirlos.',
                ),
              ],
              if (conTarjeta > 0) ...[
                const SizedBox(height: 12),
                AlertBanner(
                  icono: Icons.credit_card,
                  mensaje: 'Este mes cargaste ${Fmt.soles(conTarjeta)} a '
                      'tarjetas de crédito. Cada sol ahí puede costarte '
                      'hasta 109.83 % al año.',
                ),
              ],
              const SectionHeader('Presupuesto del mes'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      for (final p in d.presupuesto)
                        BudgetProgressTile(
                          titulo: p.categoria,
                          usado: porCategoria[p.categoria] ?? 0,
                          limite: p.monto,
                          icono: iconoCategoria(p.categoria),
                        ),
                      for (final extra in porCategoria.keys.where((k) =>
                          !d.presupuesto.any((p) => p.categoria == k)))
                        BudgetProgressTile(
                          titulo: extra,
                          usado: porCategoria[extra]!,
                          limite: 0,
                          icono: iconoCategoria(extra),
                        ),
                      if (d.presupuesto.isEmpty && porCategoria.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Agrega categorías en la hoja '
                              '"Presupuesto" de tu Excel.'),
                        ),
                    ],
                  ),
                ),
              ),
              const SectionHeader('Escenarios'),
              SegmentedButton<Escenario>(
                segments: [
                  for (final e in Escenario.values)
                    ButtonSegment(value: e, label: Text(e.etiqueta)),
                ],
                selected: {s.escenario},
                showSelectedIcon: false,
                onSelectionChanged: (v) => bloc.add(EscenarioCambiado(v.first)),
              ),
              const SizedBox(height: 12),
              _TablaEscenario(data: d, escenario: s.escenario),
            ],
          ),
        );
      },
    );
  }
}

class _TablaEscenario extends StatelessWidget {
  const _TablaEscenario({required this.data, required this.escenario});

  final FinanzasData data;
  final Escenario escenario;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final saldo = data.saldoPlanificado(escenario);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final f in data.flujo)
              ListTile(
                dense: true,
                title: Text(f.concepto),
                subtitle: f.nota.isEmpty ? null : Text(f.nota),
                trailing: MoneyText(
                  f.esIngreso ? f.valor(escenario) : -f.valor(escenario),
                  colorPorSigno: f.esIngreso,
                  style: tema.textTheme.bodyMedium,
                ),
              ),
            const Divider(),
            ListTile(
              title: Text('Saldo planificado',
                  style: tema.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              trailing: MoneyText(
                saldo,
                colorPorSigno: true,
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
