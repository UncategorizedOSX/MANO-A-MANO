import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_icons.dart';
import '../../activity/presentation/activity_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../stories/presentation/explore_screen.dart';
import '../../stories/presentation/feed_screen.dart';

/// Navegación inferior: Inicio · Explorar · Publicar · Actividad · Mi perfil.
/// Las pestañas conservan su estado y cambian con un fundido suave.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _publishIndex = 2;
  int _index = 0;
  final _visited = <int>{0};

  Widget _tab(int i) => switch (i) {
    0 => const FeedScreen(),
    1 => const ExploreScreen(),
    3 => const ActivityScreen(),
    4 => const ProfileScreen(),
    _ => const SizedBox.shrink(),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = Motion.of(context, Motion.fast);
    return Scaffold(
      body: Stack(
        children: [
          for (var i = 0; i < 5; i++)
            if (_visited.contains(i))
              // El fundido va AFUERA del TickerMode: si quedara adentro, la pestaña
              // que se oculta pausaría su propia animación y quedaría congelada,
              // visible encima de la pestaña activa.
              AnimatedOpacity(
                opacity: i == _index ? 1 : 0,
                duration: duration,
                curve: Motion.curve,
                child: IgnorePointer(
                  ignoring: i != _index,
                  child: TickerMode(
                    enabled: i == _index,
                    child: ExcludeSemantics(excluding: i != _index, child: _tab(i)),
                  ),
                ),
              ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          if (i == _publishIndex) {
            context.push('/create');
            return;
          }
          setState(() {
            _index = i;
            _visited.add(i);
          });
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(AppIcons.home),
            selectedIcon: Icon(AppIcons.homeActive),
            label: 'Inicio',
          ),
          const NavigationDestination(
            icon: Icon(AppIcons.explore),
            selectedIcon: Icon(AppIcons.exploreActive),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const SizedBox(
                width: 52,
                height: 34,
                child: Icon(AppIcons.publish, color: Colors.white, size: 22),
              ),
            ),
            label: 'Publicar',
            tooltip: 'Contá tu historia',
          ),
          const NavigationDestination(
            icon: Icon(AppIcons.activity),
            selectedIcon: Icon(AppIcons.activityActive),
            label: 'Actividad',
          ),
          const NavigationDestination(
            icon: Icon(AppIcons.profile),
            selectedIcon: Icon(AppIcons.profileActive),
            label: 'Mi perfil',
          ),
        ],
      ),
    );
  }
}
