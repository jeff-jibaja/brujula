import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/feedback_widgets.dart';

class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinanzasBloc, FinanzasState>(
      builder: (context, s) {
        final bloc = context.read<FinanzasBloc>();
        final plan = s.data.plan;
        final tema = Theme.of(context);

        if (plan.isEmpty) {
          return const EmptyState(
            icono: Icons.checklist_outlined,
            titulo: 'Sin acciones',
            mensaje: 'Agrégalas en la hoja "Plan" de tu Excel.',
          );
        }

        final hechas = s.data.accionesHechas();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$hechas de ${plan.length} acciones completadas',
                        style: tema.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: plan.isEmpty ? 0 : hechas / plan.length,
                        minHeight: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionHeader('Acciones'),
            Card(
              child: Column(
                children: [
                  for (final a in plan)
                    CheckboxListTile(
                      value: a.hecho,
                      onChanged: s.guardando
                          ? null
                          : (v) => bloc.add(AccionMarcada(a.accion, v ?? false)),
                      title: Text(
                        a.accion,
                        style: a.hecho
                            ? const TextStyle(
                                decoration: TextDecoration.lineThrough)
                            : null,
                      ),
                      subtitle: Text(
                          [a.cuando, a.impacto].where((t) => t.isNotEmpty).join(' · ')),
                      controlAffinity: ListTileControlAffinity.leading,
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
