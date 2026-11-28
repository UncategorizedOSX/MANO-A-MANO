import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand/brand_mark.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/brand/illustration.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import 'widgets/story_lists.dart';
import '../../../core/theme/app_icons.dart';

/// Inicio: todas las historias, de la más reciente a la más antigua.
/// Sin algoritmo de relevancia: cada historia tiene su lugar.
class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BrandWordmark(markSize: 30, fontSize: 17)),
      body: PagedStoryList(
        query: StoryQuery.home,
        header: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('Historias que merecen ser escuchadas', style: AppTheme.display(context, size: 22)),
        ),
        empty: EmptyState(
          illustration: Illustration.historia,
          title: 'Todavía no hay historias',
          message: 'Cada historia empieza con alguien que se anima a contarla.',
          action: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: () => context.push('/create'),
            icon: const Icon(AppIcons.edit),
            label: const Text('Contar mi historia'),
          ),
        ),
      ),
    );
  }
}
