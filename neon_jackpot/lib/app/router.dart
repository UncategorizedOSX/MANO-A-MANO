import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lobby/lobby_screen.dart';
import '../features/machine/machine_screen.dart';
import '../machines/machine_catalog.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const LobbyScreen()),
    GoRoute(
      path: '/machine/:id',
      pageBuilder: (context, state) {
        final info = MachineCatalog.byId(state.pathParameters['id']!);
        return CustomTransitionPage(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 450),
          child: MachineScreen(info: info),
          // Transición de "entrar a la máquina": zoom + fundido.
          transitionsBuilder: (_, anim, _, child) {
            final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(scale: Tween(begin: 1.12, end: 1.0).animate(curved), child: child),
            );
          },
        );
      },
    ),
  ],
);
