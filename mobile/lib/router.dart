import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/acopio_providers.dart';
import 'screens/acceso_screen.dart';
import 'screens/anunciar_entrega_screen.dart';
import 'screens/cuenta_screen.dart';
import 'screens/detalle_lote_screen.dart';
import 'screens/lotes_screen.dart';
import 'screens/marco_principal.dart';
import 'screens/precios_screen.dart';
import 'screens/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final identificado = ref.watch(sesionProvider.select((s) => s.identificado));

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final enSplash = state.matchedLocation == '/splash';
      final enAcceso = state.matchedLocation == '/acceso';
      if (!identificado && !enAcceso && !enSplash) return '/acceso';
      if (identificado && enAcceso) return '/lotes';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/acceso',
        builder: (context, state) => const AccesoScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MarcoPrincipal(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lotes',
                builder: (context, state) => const LotesScreen(),
                routes: [
                  GoRoute(
                    path: 'anunciar',
                    builder: (context, state) => const AnunciarEntregaScreen(),
                  ),
                  GoRoute(
                    path: 'detalle/:id',
                    builder: (context, state) => DetalleLoteScreen(
                      loteId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cuenta',
                builder: (context, state) => const CuentaScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/precios',
                builder: (context, state) => const PreciosScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
