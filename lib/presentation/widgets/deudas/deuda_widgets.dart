import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/finanzas_data.dart';
import '../common/feedback_widgets.dart';
import '../common/form_fields.dart';
import '../common/money_text.dart';
import 'evolucion_chart.dart';

/// Etiqueta pequeña de color (prioridad, TEA, etc.).
class Pill extends StatelessWidget {
  const Pill(this.texto, {super.key, this.color});

  final String texto;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(texto,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: c, fontWeight: FontWeight.w600)),
    );
  }
}

/// Tarjeta de una deuda con sus pagos registrados.
class DeudaCard extends StatelessWidget {
  const DeudaCard({
    super.key,
    required this.deuda,
    required this.pagos,
    required this.historial,
    required this.onRegistrarPago,
    required this.onEliminarPago,
  });

  final Deuda deuda;
  final List<Pago> pagos;
  final List<HistorialDeudaEntry> historial;
  final VoidCallback onRegistrarPago;
  final ValueChanged<Pago> onEliminarPago;

  Color _colorTea(double tea) => tea >= 0.9
      ? AppTheme.negativo
      : tea >= 0.5
          ? AppTheme.advertencia
          : AppTheme.positivo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final pagado = pagos.fold<double>(0, (s, p) => s + p.monto);
    final saldo = deuda.saldo;
    final pendiente = saldo == null ? null : (saldo - pagado);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        tilePadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        title: Text(deuda.nombre,
            style: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (deuda.prioridad != null)
                Pill('Prioridad ${deuda.prioridad}',
                    color: deuda.prioridad == 1 ? AppTheme.negativo : null),
              if (deuda.tea != null)
                Pill('TEA ${Fmt.porcentaje(deuda.tea!)}',
                    color: _colorTea(deuda.tea!)),
              if (deuda.cuota != null) Pill('Cuota ${Fmt.soles(deuda.cuota!)}'),
              if (deuda.cuotasRestantes != null)
                Pill('${deuda.cuotasRestantes} cuotas'),
            ],
          ),
        ),
        trailing: pendiente == null
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MoneyText(pendiente,
                      style: tema.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text('pendiente', style: tema.textTheme.labelSmall),
                ],
              ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (deuda.nota.isNotEmpty) ...[
            Text(deuda.nota, style: tema.textTheme.bodyMedium),
            const SizedBox(height: 8),
          ],
          if (saldo != null)
            Text(
              'Saldo del estado de cuenta: ${Fmt.soles(saldo)} · '
              'Pagado con la app: ${Fmt.soles(pagado)}',
              style: tema.textTheme.bodySmall,
            ),
          const SizedBox(height: 8),
          for (final p in pagos)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline,
                  color: AppTheme.positivo),
              title: MoneyText(p.monto),
              subtitle: Text([Fmt.fechaCorta(p.fecha), if (p.nota.isNotEmpty) p.nota]
                  .join(' · ')),
              trailing: IconButton(
                tooltip: 'Eliminar pago',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await confirmar(
                    context,
                    titulo: 'Eliminar pago',
                    mensaje: '¿Eliminar el pago de ${Fmt.soles(p.monto)}?',
                  );
                  if (ok) onEliminarPago(p);
                },
              ),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onRegistrarPago,
                  icon: const Icon(Icons.add),
                  label: const Text('Registrar pago'),
                ),
              ),
              if (historial.isNotEmpty) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Ver evolución',
                  icon: const Icon(Icons.show_chart),
                  onPressed: () => mostrarHojaFormulario<void>(
                    context,
                    titulo: 'Evolución de ${deuda.nombre}',
                    contenido: EvolucionChart(historial: historial),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Formulario para registrar un pago a una deuda.
class PagoForm extends StatefulWidget {
  const PagoForm({super.key, required this.deuda});

  final Deuda deuda;

  static Future<Pago?> mostrar(BuildContext context, Deuda deuda) =>
      mostrarHojaFormulario<Pago>(
        context,
        titulo: 'Pago a ${deuda.nombre}',
        contenido: PagoForm(deuda: deuda),
      );

  @override
  State<PagoForm> createState() => _PagoFormState();
}

class _PagoFormState extends State<PagoForm> {
  final _form = GlobalKey<FormState>();
  late final _monto = TextEditingController(
      text: widget.deuda.cuota?.toStringAsFixed(2) ?? '');
  final _nota = TextEditingController();
  DateTime _fecha = DateTime.now();

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Pago(
        id: 'p${DateTime.now().microsecondsSinceEpoch}',
        fecha: DateTime(_fecha.year, _fecha.month, _fecha.day),
        deuda: widget.deuda.nombre,
        monto: AmountField.leer(_monto.text)!,
        nota: _nota.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        children: [
          AmountField(controller: _monto, autofocus: true),
          const SizedBox(height: 16),
          AppTextField(controller: _nota, label: 'Nota (opcional)'),
          const SizedBox(height: 16),
          DateField(fecha: _fecha, onChanged: (f) => setState(() => _fecha = f)),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Registrar pago', onPressed: _guardar),
        ],
      ),
    );
  }
}
