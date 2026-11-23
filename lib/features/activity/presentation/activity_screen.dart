import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/presentation/widgets/story_lists.dart';

/// Actividad: historias guardadas y acompañadas.
/// (Fase 2 agrega notificaciones e historias seguidas.)
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Actividad'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.bookmark_border), text: 'Guardadas'),
            Tab(icon: Icon(Icons.volunteer_activism_outlined), text: 'Acompañadas'),
          ]),
        ),
        body: TabBarView(children: [
          SimpleStoryList(
            provider: savedStoriesProvider,
            empty: const EmptyState(
              icon: Icons.bookmark_border,
              title: 'No guardaste historias',
              message: 'Tocá el marcador en una historia para volver a ella cuando quieras.',
            ),
          ),
          SimpleStoryList(
            provider: supportedStoriesProvider,
            empty: const EmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'Todavía no acompañás historias',
              message: 'Acompañar es decirle a alguien que no está sola o solo.',
            ),
          ),
        ]),
      ),
    );
  }
}
