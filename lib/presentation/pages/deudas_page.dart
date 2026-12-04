import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/finanzas_data.dart';
import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/summary_card.dart';
import '../widgets/deudas/deuda_widgets.dart';
import '../widgets/deudas/evolucion_anual_chart.dart';

class DeudasPage extends StatelessWidget {
  const DeudasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinanzasBloc, FinanzasState>(
      builder: (context, s) {
        final bloc = context.read<FinanzasBloc>();
        final d = s.data;
        final tarjetas = d.deudasOrdenadas().where((x) => x.esTarjeta).toList();
        final otras = d.deudasOrdenadas().where((x) => !x.esTarjeta).toList();

        if (d.deudas.isEmpty) {
          return const EmptyState(
            icono: Icons.credit_card_off_outlined,
            titulo: 'Sin deudas registradas',
            mensaje: 'Agrégalas en la hoja "Deudas" de tu Excel.',
          );
        }

        Widget tarjeta(Deuda deuda) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DeudaCard(
                deuda: deuda,
                pagos: d.pagosDe(deuda.nombre),
                historial: d.historialDe(deuda.nombre),
                onRegistrarPago: () async {
                  final pago = await PagoForm.mostrar(context, deuda);
                  if (pago != null) bloc.add(PagoAgregado(pago));
                },
                onEliminarPago: (p) => bloc.add(PagoEliminado(p.id)),
              ),
            );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    titulo: 'Deuda en tarjetas',
                    monto: d.totalDeudaTarjetas(),
                    icono: Icons.credit_card,
                    subtitulo: 'según estados de cuenta',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SummaryCard(
                    titulo: 'Pagado este mes',
                    monto: d.totalPagadoEnMes(s.mes),
                    icono: Icons.task_alt,
                    subtitulo: 'registrado en la app',
                  ),
                ),
              ],
            ),
            if (d.historial.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Evolución anual de tu deuda total',
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 8),
                      EvolucionAnualChart(porAnio: d.historialTotalAnual()),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const AlertBanner(
              tipo: TipoAviso.info,
              mensaje: 'Paga el mínimo en todas y pon cada sol extra en la de '
                  'prioridad 1 (la de TEA más alta).',
            ),
            const SectionHeader('Tarjetas de crédito'),
            for (final x in tarjetas) tarjeta(x),
            if (otras.isNotEmpty) const SectionHeader('Otras deudas'),
            for (final x in otras) tarjeta(x),
          ],
        );
      },
    );
  }
}
