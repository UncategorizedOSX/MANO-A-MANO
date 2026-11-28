import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/presentation/widgets/story_lists.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/brand/illustration.dart';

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
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(AppIcons.save), text: 'Guardadas'),
              Tab(icon: Icon(AppIcons.accompany), text: 'Acompañadas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SimpleStoryList(
              provider: savedStoriesProvider,
              heroScope: 'saved',
              empty: const EmptyState(
                illustration: Illustration.guardadas,
                title: 'No guardaste historias',
                message: 'Tocá el marcador en una historia para volver a ella cuando quieras.',
              ),
            ),
            SimpleStoryList(
              provider: supportedStoriesProvider,
              heroScope: 'supported',
              empty: const EmptyState(
                illustration: Illustration.acompanar,
                title: 'Todavía no acompañás historias',
                message: 'Acompañar es decirle a alguien que no está sola o solo.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
