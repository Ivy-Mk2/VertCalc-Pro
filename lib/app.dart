import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/bottom_nav.dart';
import 'features/calculations/presentation/calculation_hub_screen.dart';
import 'features/calculations/presentation/rectangular_screen.dart';
import 'features/calculations/presentation/trapezoidal_screen.dart';
import 'features/calculations/presentation/triangular_screen.dart';
import 'features/curve/presentation/curve_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/settings/application/settings_controller.dart';
import 'features/settings/presentation/settings_screen.dart';

class VertCalcProApp extends ConsumerStatefulWidget {
  const VertCalcProApp({super.key});

  @override
  ConsumerState<VertCalcProApp> createState() => _VertCalcProAppState();
}

class _VertCalcProAppState extends ConsumerState<VertCalcProApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es');
    _router = _buildRouter();
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell shell,
          ) {
            return _MainScaffold(shell: shell);
          },
          branches: <StatefulShellBranch>[
            // Home + sub-rutas de cálculo
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/',
                  builder: (BuildContext _, GoRouterState __) =>
                      const HomeScreen(),
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'calculation/rectangular',
                      builder: (BuildContext _, GoRouterState __) =>
                          const RectangularScreen(),
                    ),
                    GoRoute(
                      path: 'calculation/triangular',
                      builder: (BuildContext _, GoRouterState __) =>
                          const TriangularScreen(),
                    ),
                    GoRoute(
                      path: 'calculation/trapezoidal',
                      builder: (BuildContext _, GoRouterState __) =>
                          const TrapezoidalScreen(),
                    ),
                  ],
                ),
              ],
            ),
            // Hub de cálculo
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/calculation',
                  builder: (BuildContext _, GoRouterState __) =>
                      const CalculationHubScreen(),
                ),
              ],
            ),
            // Curva H–Q
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/curve',
                  builder: (BuildContext _, GoRouterState __) =>
                      const CurveScreen(embedded: true),
                ),
              ],
            ),
            // Ajustes
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: '/settings',
                  builder: (BuildContext _, GoRouterState __) =>
                      const SettingsScreen(embedded: true),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsState s = ref.watch(settingsControllerProvider);
    return MaterialApp.router(
      title: 'VertCalc Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: s.highContrast),
      routerConfig: _router,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(s.textSize.scale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class _MainScaffold extends StatelessWidget {
  const _MainScaffold({required this.shell});

  final StatefulNavigationShell shell;

  /// Mapea sub-rutas de cálculo (ej. /calculation/rectangular) al tab
  /// "Cálculo" para que la barra inferior refleje la sección correcta.
  int _displayedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/calculation')) return 1;
    return shell.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    final int index = _displayedIndex(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: BottomNav(
        currentIndex: index,
        onTap: (int i) {
          // Si tocan el tab de la rama activa y estamos en una sub-ruta,
          // resetear al inicio de la rama (`initialLocation`).
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
      ),
    );
  }
}
