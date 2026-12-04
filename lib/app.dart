import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/drive_datasource.dart';
import 'data/datasources/google_auth_datasource.dart';
import 'data/datasources/local_cache_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/finanzas_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/finanzas/finanzas_bloc.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/login_page.dart';

class FinanzasApp extends StatefulWidget {
  const FinanzasApp({super.key});

  @override
  State<FinanzasApp> createState() => _FinanzasAppState();
}

class _FinanzasAppState extends State<FinanzasApp> {
  // Dependencias creadas una sola vez.
  late final GoogleAuthDataSource _googleAuth = GoogleAuthDataSource();
  late final AuthRepository authRepo = AuthRepository(_googleAuth);
  late final FinanzasRepository finanzasRepo = FinanzasRepository(
    auth: _googleAuth,
    drive: DriveDataSource(),
    cache: LocalCacheDataSource(),
  );

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepo),
        RepositoryProvider.value(value: finanzasRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => AuthBloc(authRepo)..add(const AuthIniciado())),
          BlocProvider(create: (_) => FinanzasBloc(finanzasRepo)),
        ],
        child: MaterialApp(
          title: 'Mis finanzas',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.claro(),
          darkTheme: AppTheme.oscuro(),
          locale: const Locale('es', 'PE'),
          supportedLocales: const [Locale('es', 'PE'), Locale('es')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

/// Muestra el login o la app según la sesión.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.desconocido:
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          case AuthStatus.verificando:
            // Mientras verifica, deja el login visible (con su botón cargando).
            return state.usuario == null
                ? const LoginPage()
                : const HomePage();
          case AuthStatus.autenticado:
            return const HomePage();
          case AuthStatus.noAutenticado:
            return const LoginPage();
        }
      },
    );
  }
}
