import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/finanzas_data.dart';
import '../common/feedback_widgets.dart';
import '../common/form_fields.dart';
import '../common/money_text.dart';

/// Ícono según la categoría del gasto.
IconData iconoCategoria(String categoria) {
  final c = categoria.toLowerCase();
  if (c.contains('comida') || c.contains('mercado')) return Icons.restaurant;
  if (c.contains('servicio')) return Icons.receipt_long;
  if (c.contains('farmacia') || c.contains('salud')) return Icons.local_pharmacy;
  if (c.contains('transporte') || c.contains('gasolina')) {
    return Icons.directions_car;
  }
  if (c.contains('beb')) return Icons.child_friendly;
  if (c.contains('hogar') || c.contains('casa')) return Icons.home_outlined;
  if (c.contains('ocio') || c.contains('salida')) return Icons.celebration;
  if (c.contains('educ') || c.contains('univ')) return Icons.school_outlined;
  return Icons.category_outlined;
}

/// Fila de un gasto en la lista. Mantén presionado para eliminar.
class GastoTile extends StatelessWidget {
  const GastoTile({super.key, required this.gasto, required this.onEliminar});

  final Gasto gasto;
  final VoidCallback onEliminar;

  String get _titulo =>
      gasto.descripcion.isEmpty ? gasto.categoria : gasto.descripcion;

  Future<void> _confirmarEliminar(BuildContext context) async {
    final ok = await confirmar(
      context,
      titulo: 'Eliminar gasto',
      mensaje: '¿Eliminar "$_titulo" de ${Fmt.soles(gasto.monto)}? '
          'También se borra del Excel.',
    );
    if (ok) onEliminar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return ListTile(
      onLongPress: () => _confirmarEliminar(context),
      leading: CircleAvatar(
        backgroundColor: tema.colorScheme.secondaryContainer,
        child: Icon(iconoCategoria(gasto.categoria),
            color: tema.colorScheme.onSecondaryContainer, size: 20),
      ),
      title: Text(_titulo, overflow: TextOverflow.ellipsis),
      subtitle: Row(
        children: [
          Flexible(
            child: Text('${gasto.categoria} · ${gasto.metodo}',
                overflow: TextOverflow.ellipsis),
          ),
          if (gasto.conTarjeta) ...[
            const SizedBox(width: 4),
            const Icon(Icons.credit_card, size: 14, color: AppTheme.advertencia),
          ],
        ],
      ),
      trailing: MoneyText(gasto.monto,
          style: tema.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}

/// Formulario para registrar un gasto. Devuelve el [Gasto] con Navigator.pop.
class GastoForm extends StatefulWidget {
  const GastoForm({super.key, required this.categorias});

  final List<String> categorias;

  static Future<Gasto?> mostrar(BuildContext context, List<String> categorias) =>
      mostrarHojaFormulario<Gasto>(
        context,
        titulo: 'Nuevo gasto',
        contenido: GastoForm(categorias: categorias),
      );

  @override
  State<GastoForm> createState() => _GastoFormState();
}

class _GastoFormState extends State<GastoForm> {
  final _form = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final _descripcion = TextEditingController();
  late String _categoria = widget.categorias.first;
  String _metodo = AppConfig.metodosPago.first;
  DateTime _fecha = DateTime.now();

  @override
  void dispose() {
    _monto.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Gasto(
        id: 'g${DateTime.now().microsecondsSinceEpoch}',
        fecha: DateTime(_fecha.year, _fecha.month, _fecha.day),
        categoria: _categoria,
        descripcion: _descripcion.text.trim(),
        monto: AmountField.leer(_monto.text)!,
        metodo: _metodo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmountField(controller: _monto, autofocus: true),
          const SizedBox(height: 16),
          AppTextField(
            controller: _descripcion,
            label: 'Descripción',
            hint: 'Ej.: mercado, luz, taxi',
          ),
          const SizedBox(height: 16),
          ChoiceChipsField(
            label: 'Categoría',
            opciones: widget.categorias,
            seleccion: _categoria,
            onChanged: (c) => setState(() => _categoria = c),
          ),
          const SizedBox(height: 16),
          ChoiceChipsField(
            label: 'Método de pago',
            opciones: AppConfig.metodosPago,
            seleccion: _metodo,
            esAdvertencia: AppConfig.esTarjetaCredito,
            onChanged: (m) => setState(() => _metodo = m),
          ),
          if (AppConfig.esTarjetaCredito(_metodo)) ...[
            const SizedBox(height: 12),
            const AlertBanner(
              mensaje: 'Este gasto va a una tarjeta de crédito. Tu plan es '
                  'dejar de usarlas: si puedes, paga con débito o efectivo.',
            ),
          ],
          const SizedBox(height: 16),
          DateField(fecha: _fecha, onChanged: (f) => setState(() => _fecha = f)),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Guardar gasto', onPressed: _guardar),
        ],
      ),
    );
  }
}
