import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/finanzas/finanzas_bloc.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/form_fields.dart';
import '../widgets/gastos/gasto_widgets.dart';
import 'deudas_page.dart';
import 'estado_cuenta_page.dart';
import 'gastos_page.dart';
import 'plan_page.dart';
import 'resumen_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _indice = 0;

  static const _titulos = ['Resumen', 'Gastos', 'Deudas', 'Plan'];

  @override
  void initState() {
    super.initState();
    context.read<FinanzasBloc>().add(const FinanzasCargadas());
  }

  Future<void> _nuevoGasto() async {
    final bloc = context.read<FinanzasBloc>();
    final gasto = await GastoForm.mostrar(context, bloc.state.data.categorias());
    if (gasto != null) bloc.add(GastoAgregado(gasto));
  }

  void _subirEstadoCuenta() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EstadoCuentaPage()),
    );
  }

  void _cerrarSesion() {
    context.read<FinanzasBloc>().add(const FinanzasReiniciadas());
    context.read<AuthBloc>().add(const AuthLogoutSolicitado());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FinanzasBloc, FinanzasState>(
      listenWhen: (a, b) => b.mensaje != null && a.mensaje != b.mensaje,
      listener: (context, state) {
        final m = ScaffoldMessenger.of(context);
        m.hideCurrentSnackBar();
        m.showSnackBar(SnackBar(
          content: Text(state.mensaje!),
          backgroundColor:
              state.mensajeEsError ? Theme.of(context).colorScheme.error : null,
        ));
        context.read<FinanzasBloc>().add(const MensajeLeido());
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titulos[_indice]),
            actions: [
              IconButton(
                tooltip: 'Actualizar desde Drive',
                icon: const Icon(Icons.refresh),
                onPressed: state.guardando
                    ? null
                    : () => context
                        .read<FinanzasBloc>()
                        .add(const FinanzasCargadas()),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'salir') _cerrarSesion();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'salir', child: Text('Cerrar sesión')),
                ],
              ),
            ],
          ),
          body: _cuerpo(context, state),
          floatingActionButton: _fab(state),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _indice,
            onDestinationSelected: (i) => setState(() => _indice = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Resumen'),
              NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Gastos'),
              NavigationDestination(
                  icon: Icon(Icons.credit_card_outlined),
                  selectedIcon: Icon(Icons.credit_card),
                  label: 'Deudas'),
              NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist),
                  label: 'Plan'),
            ],
          ),
        );
      },
    );
  }

  Widget? _fab(FinanzasState state) {
    if (state.status != FinanzasStatus.listo) return null;
    if (_indice <= 1) {
      return FloatingActionButton.extended(
        onPressed: state.guardando ? null : _nuevoGasto,
        icon: const Icon(Icons.add),
        label: const Text('Gasto'),
      );
    }
    if (_indice == 2) {
      return FloatingActionButton.extended(
        onPressed: state.guardando ? null : _subirEstadoCuenta,
        icon: const Icon(Icons.upload_file),
        label: const Text('Estado de cuenta'),
      );
    }
    return null;
  }

  Widget _cuerpo(BuildContext context, FinanzasState state) {
    switch (state.status) {
      case FinanzasStatus.inicial:
      case FinanzasStatus.cargando:
        return const Center(child: CircularProgressIndicator());
      case FinanzasStatus.necesitaPermiso:
        return EmptyState(
          icono: Icons.add_to_drive_outlined,
          titulo: 'Da acceso a tu Google Drive',
          mensaje: 'La app guarda tus gastos en el archivo Finanzas_Jeff.xlsx '
              'de tu Drive. Solo puede ver los archivos que ella misma crea.',
          accion: SizedBox(
            width: 260,
            child: PrimaryButton(
              label: 'Dar acceso',
              icono: Icons.lock_open,
              onPressed: () => context
                  .read<FinanzasBloc>()
                  .add(const FinanzasCargadas(interactivo: true)),
            ),
          ),
        );
      case FinanzasStatus.error:
        return EmptyState(
          icono: Icons.cloud_off_outlined,
          titulo: 'No se pudo leer tu Excel',
          mensaje: 'Revisa tu conexión a internet e inténtalo de nuevo.',
          accion: SizedBox(
            width: 220,
            child: PrimaryButton(
              label: 'Reintentar',
              icono: Icons.refresh,
              onPressed: () =>
                  context.read<FinanzasBloc>().add(const FinanzasCargadas()),
            ),
          ),
        );
      case FinanzasStatus.listo:
        return IndexedStack(
          index: _indice,
          children: const [
            ResumenPage(),
            GastosPage(),
            DeudasPage(),
            PlanPage(),
          ],
        );
    }
  }
}
