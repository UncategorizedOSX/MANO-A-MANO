import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import 'story_card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedStoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Guardadas')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(savedStoriesProvider.future),
        child: saved.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(savedStoriesProvider)),
          data: (list) => list.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.bookmark_border,
                    title: 'No guardaste historias',
                    message: 'Guardá las historias que quieras seguir para volver a ellas.',
                  ),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 32),
                  itemCount: list.length,
                  itemBuilder: (_, i) => StoryCard(story: list[i]),
                ),
        ),
      ),
    );
  }
}
