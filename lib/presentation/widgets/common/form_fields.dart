import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/formatters.dart';

/// Campo para montos en soles. Acepta "12.50" o "12,50".
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Monto',
    this.autofocus = false,
    this.permitirCero = false,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;

  /// Si es `true`, acepta 0 (p. ej. una deuda ya pagada). Por defecto exige
  /// un monto mayor a cero (un gasto o pago no pueden ser cero).
  final bool permitirCero;

  static double? leer(String texto) =>
      double.tryParse(texto.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      style: Theme.of(context)
          .textTheme
          .headlineSmall
          ?.copyWith(fontWeight: FontWeight.w600),
      decoration: InputDecoration(labelText: label, prefixText: 'S/ '),
      validator: (v) {
        final n = leer(v ?? '');
        if (n == null || (permitirCero ? n < 0 : n <= 0)) {
          return permitirCero
              ? 'Ingresa un monto válido'
              : 'Ingresa un monto mayor a cero';
        }
        return null;
      },
    );
  }
}

/// Campo para porcentajes (p. ej. TEA). Se muestra/edita como "64.78" y se
/// guarda como fracción (0.6478).
class PercentField extends StatelessWidget {
  const PercentField({
    super.key,
    required this.controller,
    this.label = 'TEA (%)',
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;

  static double? leer(String texto) {
    final n = double.tryParse(texto.trim().replaceAll(',', '.'));
    return n == null ? null : n / 100;
  }

  /// Para precargar el campo a partir de una fracción (0.6478 → "64.78").
  static String formatear(double fraccion) {
    final texto = (fraccion * 100).toStringAsFixed(2);
    return texto.endsWith('.00')
        ? texto.substring(0, texto.length - 3)
        : texto;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      decoration: InputDecoration(labelText: label, suffixText: '%'),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return null;
        if (leer(v) == null) return 'Ingresa un porcentaje válido';
        return null;
      },
    );
  }
}

/// Campo de texto simple con la misma apariencia que el resto.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obligatorio = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obligatorio;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: obligatorio
          ? (v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null
          : null,
    );
  }
}

/// Grupo de chips de selección única.
class ChoiceChipsField extends StatelessWidget {
  const ChoiceChipsField({
    super.key,
    required this.label,
    required this.opciones,
    required this.seleccion,
    required this.onChanged,
    this.esAdvertencia,
  });

  final String label;
  final List<String> opciones;
  final String? seleccion;
  final ValueChanged<String> onChanged;

  /// Marca en otro color las opciones "peligrosas" (p. ej. tarjeta de crédito).
  final bool Function(String opcion)? esAdvertencia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tema.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in opciones)
              ChoiceChip(
                label: Text(o),
                selected: o == seleccion,
                onSelected: (_) => onChanged(o),
                selectedColor: (esAdvertencia?.call(o) ?? false)
                    ? tema.colorScheme.errorContainer
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}

/// Selector de fecha que muestra "jueves 3 de diciembre".
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.fecha,
    required this.onChanged,
    this.label = 'Fecha',
  });

  final DateTime fecha;
  final ValueChanged<DateTime> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final elegida = await showDatePicker(
          context: context,
          initialDate: fecha,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (elegida != null) onChanged(elegida);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(Fmt.fechaLarga(fecha)),
      ),
    );
  }
}

/// Botón principal con estado de carga.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icono,
    this.cargando = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icono;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: cargando ? null : onPressed,
        icon: cargando
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icono ?? Icons.check),
        label: Text(label),
      ),
    );
  }
}

/// Hoja inferior estándar para formularios.
Future<T?> mostrarHojaFormulario<T>(
  BuildContext context, {
  required String titulo,
  required Widget contenido,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titulo, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            contenido,
          ],
        ),
      ),
    ),
  );
}
