import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/formatters.dart';
import '../../data/datasources/texto_extractor_datasource.dart';
import '../../data/models/finanzas_data.dart';
import '../../data/parsers/estado_cuenta_extraido.dart';
import '../../data/parsers/estado_cuenta_parser.dart';
import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/form_fields.dart';

enum _Paso { elegirBanco, extrayendo, confirmar, error }

/// Sube un estado de cuenta (PDF o foto, sin contraseña), extrae los datos
/// localmente (sin IA en la nube) y los deja revisar antes de guardarlos.
class EstadoCuentaPage extends StatefulWidget {
  const EstadoCuentaPage({super.key});

  @override
  State<EstadoCuentaPage> createState() => _EstadoCuentaPageState();
}

class _EstadoCuentaPageState extends State<EstadoCuentaPage> {
  static const _bancos = ['BCP', 'Interbank', 'SIP'];

  _Paso _paso = _Paso.elegirBanco;
  String? _banco;
  String? _error;
  EstadoCuentaExtraido? _extraido;

  Banco _bancoEnum(String nombre) => switch (nombre) {
        'BCP' => Banco.bcp,
        'Interbank' => Banco.interbank,
        _ => Banco.sip,
      };

  Future<void> _elegirArchivo() async {
    final archivos = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    final ruta = archivos.isEmpty ? null : archivos.single.path;
    if (ruta == null || _banco == null) return;

    setState(() => _paso = _Paso.extrayendo);
    try {
      final texto = await TextoExtractorDataSource().extraerTexto(File(ruta));
      debugPrint('[EstadoCuenta] texto extraído (${texto.length} caracteres):');
      debugPrint(texto);
      final extraido = EstadoCuentaParser.parse(_bancoEnum(_banco!), texto);
      debugPrint('[EstadoCuenta] parseado: saldo=${extraido.saldo} '
          'tea=${extraido.tea} cuota=${extraido.cuota} '
          'cuotasRestantes=${extraido.cuotasRestantes} '
          'fechaPago=${extraido.fechaPago} lineaCredito=${extraido.lineaCredito}');
      setState(() {
        _extraido = extraido;
        _paso = _Paso.confirmar;
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudo leer ese archivo: $e';
        _paso = _Paso.error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estado de cuenta')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (_paso) {
          _Paso.elegirBanco => _vistaElegirBanco(),
          _Paso.extrayendo => const Center(child: CircularProgressIndicator()),
          _Paso.confirmar => _ConfirmacionForm(
              banco: _banco!,
              extraido: _extraido!,
            ),
          _Paso.error => _vistaError(),
        },
      ),
    );
  }

  Widget _vistaElegirBanco() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AlertBanner(
          tipo: TipoAviso.info,
          mensaje: 'El PDF o la foto se analizan solo en tu teléfono, sin '
              'subirlos a ningún servicio. No deben tener contraseña.',
        ),
        const SizedBox(height: 20),
        ChoiceChipsField(
          label: '¿De qué entidad es el estado de cuenta?',
          opciones: _bancos,
          seleccion: _banco,
          onChanged: (b) => setState(() => _banco = b),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Elegir archivo',
          icono: Icons.upload_file,
          onPressed: _banco == null ? null : _elegirArchivo,
        ),
      ],
    );
  }

  Widget _vistaError() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlertBanner(tipo: TipoAviso.error, mensaje: _error ?? 'Error'),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Reintentar',
          icono: Icons.refresh,
          onPressed: () => setState(() => _paso = _Paso.elegirBanco),
        ),
      ],
    );
  }
}

/// Formulario donde se revisan/corrigen los valores extraídos antes de
/// guardarlos en el Excel.
class _ConfirmacionForm extends StatefulWidget {
  const _ConfirmacionForm({required this.banco, required this.extraido});

  final String banco;
  final EstadoCuentaExtraido extraido;

  @override
  State<_ConfirmacionForm> createState() => _ConfirmacionFormState();
}

class _ConfirmacionFormState extends State<_ConfirmacionForm> {
  final _form = GlobalKey<FormState>();
  late final _nombre =
      TextEditingController(text: widget.extraido.nombreSugerido);
  late final _saldo = TextEditingController(
      text: widget.extraido.saldo?.toStringAsFixed(2) ?? '');
  late final _tea = TextEditingController(
      text: widget.extraido.tea == null
          ? ''
          : PercentField.formatear(widget.extraido.tea!));
  late final _cuota = TextEditingController(
      text: widget.extraido.cuota?.toStringAsFixed(2) ?? '');
  late final _cuotasRestantes = TextEditingController(
      text: widget.extraido.cuotasRestantes?.toString() ?? '');
  final _nota = TextEditingController();
  late String _tipo = widget.extraido.tipoSugerido;
  late DateTime _fecha = widget.extraido.fechaPago ?? DateTime.now();

  @override
  void dispose() {
    _nombre.dispose();
    _saldo.dispose();
    _tea.dispose();
    _cuota.dispose();
    _cuotasRestantes.dispose();
    _nota.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    final nombre = _nombre.text.trim();
    final saldo = double.tryParse(_saldo.text.trim().replaceAll(',', '.'));
    final tea = _tea.text.trim().isEmpty ? null : PercentField.leer(_tea.text);
    final cuota =
        _cuota.text.trim().isEmpty ? null : AmountField.leer(_cuota.text);
    final cuotasRestantes = int.tryParse(_cuotasRestantes.text.trim());

    final deuda = Deuda(
      nombre: nombre,
      tipo: _tipo,
      saldo: saldo,
      tea: tea,
      cuota: cuota,
      cuotasRestantes: cuotasRestantes,
    );
    final entrada = HistorialDeudaEntry(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      fecha: DateTime(_fecha.year, _fecha.month, _fecha.day),
      deuda: nombre,
      saldo: saldo ?? 0,
      tea: tea,
      cuota: cuota,
      cuotasRestantes: cuotasRestantes,
      nota: _nota.text.trim(),
    );

    context.read<FinanzasBloc>().add(DeudaActualizada(deuda, entrada));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Revisa los datos antes de guardar. Puedes corregir cualquier '
              'valor.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (widget.extraido.saldo == null) ...[
              const SizedBox(height: 12),
              const AlertBanner(
                tipo: TipoAviso.advertencia,
                mensaje: 'No pude reconocer los montos de este archivo. '
                    'Complétalos a mano antes de guardar.',
              ),
            ],
            const SizedBox(height: 16),
            AppTextField(
                controller: _nombre, label: 'Nombre de la deuda', obligatorio: true),
            const SizedBox(height: 16),
            ChoiceChipsField(
              label: 'Tipo',
              opciones: const ['Tarjeta', 'Préstamo'],
              seleccion: _tipo,
              onChanged: (v) => setState(() => _tipo = v),
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: _saldo,
              label: 'Saldo / deuda total',
              permitirCero: true,
            ),
            const SizedBox(height: 16),
            PercentField(controller: _tea, label: 'TEA (%)'),
            const SizedBox(height: 16),
            AmountField(
              controller: _cuota,
              label: 'Cuota del mes',
              permitirCero: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
                controller: _cuotasRestantes, label: 'Cuotas restantes (opcional)'),
            const SizedBox(height: 16),
            DateField(
              fecha: _fecha,
              label: 'Fecha de este estado de cuenta',
              onChanged: (f) => setState(() => _fecha = f),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Se registrará en el historial como ${Fmt.mes(_fecha)}. Si '
                'ya habías subido un estado de ese mes, lo reemplaza (no '
                'se duplica).',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _nota, label: 'Nota (opcional)'),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Guardar', onPressed: _guardar),
          ],
        ),
      ),
    );
  }
}
