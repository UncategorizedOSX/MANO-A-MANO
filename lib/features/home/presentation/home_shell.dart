import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../activity/presentation/activity_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../stories/presentation/explore_screen.dart';
import '../../stories/presentation/feed_screen.dart';

/// Navegación inferior: Inicio · Explorar · Publicar · Actividad · Mi perfil.
/// "Publicar" es un botón destacado que abre "Contá tu historia".
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _publishIndex = 2;
  int _index = 0;

  // Las pestañas se construyen al visitarlas por primera vez y luego se conservan.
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
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [for (var i = 0; i < 5; i++) _visited.contains(i) ? _tab(i) : const SizedBox.shrink()],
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
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          const NavigationDestination(
              icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(
            icon: Container(
              width: 52,
              height: 32,
              decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.add, color: scheme.onPrimary, size: 26),
            ),
            label: 'Publicar',
            tooltip: 'Contá tu historia',
          ),
          const NavigationDestination(
              icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Actividad'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Mi perfil'),
        ],
      ),
    );
  }
}
