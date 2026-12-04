import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../widgets/common/feedback_widgets.dart';
import '../widgets/common/form_fields.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final bloc = context.read<AuthBloc>();
              return Column(
                children: [
                  const Spacer(),
                  Icon(Icons.savings_outlined,
                      size: 72, color: tema.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text('Mis finanzas',
                      style: tema.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    'Controla tus gastos y deudas. Tus datos se guardan en un '
                    'Excel en tu Google Drive.',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodyLarge
                        ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                  ),
                  const Spacer(),
                  if (state.error != null) ...[
                    AlertBanner(mensaje: state.error!, tipo: TipoAviso.error),
                    const SizedBox(height: 16),
                  ],
                  if (bloc.permiteIniciarSesion)
                    PrimaryButton(
                      label: 'Iniciar sesión con Google',
                      icono: Icons.login,
                      cargando: state.status == AuthStatus.verificando,
                      onPressed: () => bloc.add(const AuthLoginSolicitado()),
                    )
                  else
                    const AlertBanner(
                      mensaje: 'Esta plataforma no permite iniciar sesión '
                          'con Google desde la app. Usa Android o iPhone.',
                    ),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
