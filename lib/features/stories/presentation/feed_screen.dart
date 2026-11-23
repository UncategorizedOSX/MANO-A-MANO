import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import 'widgets/story_lists.dart';

/// Inicio: todas las historias, de la más reciente a la más antigua.
/// Sin algoritmo de relevancia: cada historia tiene su lugar.
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Icon(Icons.handshake_outlined, color: theme.colorScheme.primary, size: 28),
          const SizedBox(width: 10),
          const Text('MANO A MANO', style: TextStyle(letterSpacing: 1.2)),
        ]),
      ),
      body: PagedStoryList(
        query: StoryQuery.home,
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('Historias que merecen ser escuchadas',
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        empty: EmptyState(
          icon: Icons.auto_stories_outlined,
          title: 'Todavía no hay historias',
          message: 'Cada historia empieza con alguien que se anima a contarla.',
          action: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: () => context.push('/create'),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Contar mi historia'),
          ),
        ),
      ),
    );
  }
}
