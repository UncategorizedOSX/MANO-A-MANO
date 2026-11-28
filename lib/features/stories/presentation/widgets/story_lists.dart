import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion.dart';
import '../../../../core/utils/errors.dart';
import '../../../../core/widgets/common.dart';
import '../../data/story_providers.dart';
import '../../domain/story.dart';
import 'story_card.dart';

/// Lista paginada con scroll infinito y pull-to-refresh para una [StoryQuery].
class PagedStoryList extends ConsumerStatefulWidget {
  const PagedStoryList({super.key, required this.query, required this.empty, this.header});
  final StoryQuery query;
  final Widget empty;
  final Widget? header;

  @override
  ConsumerState<PagedStoryList> createState() => _PagedStoryListState();
}

class _PagedStoryListState extends ConsumerState<PagedStoryList> {
  final _scroll = ScrollController();

  /// Las tarjetas sólo se animan la primera vez que aparecen.
  final _seen = <String>{};

  Widget _animatedCard(Story s, int index) {
    final first = _seen.add(s.id);
    final card = StoryCard(story: s, heroScope: 'q${widget.query.hashCode}');
    return first
        ? FadeSlideIn(
            delay: Duration(milliseconds: 40 * (index % 4)),
            child: card,
          )
        : card;
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 600) {
        ref.read(feedProvider(widget.query).notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = feedProvider(widget.query);
    final feed = ref.watch(provider);
    final theme = Theme.of(context);

    List<Widget> leading() => [if (widget.header != null) widget.header!];

    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: feed.when(
        loading: () => ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [...leading(), const StoryCardSkeleton(), const StoryCardSkeleton(withImage: false)],
        ),
        error: (e, _) => ListView(
          children: [
            ...leading(),
            const SizedBox(height: 40),
            ErrorView(error: e, onRetry: () => ref.invalidate(provider)),
          ],
        ),
        data: (state) {
          if (state.stories.isEmpty) {
            return ListView(children: [...leading(), const SizedBox(height: 40), widget.empty]);
          }
          final head = leading();
          return ListView.builder(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 4, bottom: 32),
            itemCount: head.length + state.stories.length + 1,
            itemBuilder: (context, i) {
              if (i < head.length) return head[i];
              final idx = i - head.length;
              if (idx < state.stories.length) return _animatedCard(state.stories[idx], idx);
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: state.loadMoreError != null
                      ? Column(
                          children: [
                            Text(friendlyError(state.loadMoreError!), textAlign: TextAlign.center),
                            TextButton(
                              onPressed: () => ref.read(provider.notifier).loadMore(retry: true),
                              child: const Text('Reintentar'),
                            ),
                          ],
                        )
                      : state.hasMore
                      ? const CircularProgressIndicator()
                      : Text('Viste todas las historias de esta lista', style: theme.textTheme.bodySmall),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Lista simple para colecciones acotadas (guardadas, acompañadas, de un perfil).
class SimpleStoryList extends ConsumerWidget {
  const SimpleStoryList({super.key, required this.provider, required this.empty, this.heroScope = 'simple'});
  final FutureProvider<List<Story>> provider;
  final Widget empty;
  final String heroScope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(provider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      child: async.when(
        loading: () => const StoryListSkeleton(),
        error: (e, _) => ListView(
          children: [
            const SizedBox(height: 40),
            ErrorView(error: e, onRetry: () => ref.invalidate(provider)),
          ],
        ),
        data: (list) => list.isEmpty
            ? ListView(children: [const SizedBox(height: 60), empty])
            : ListView.builder(
                padding: const EdgeInsets.only(top: 4, bottom: 32),
                itemCount: list.length,
                itemBuilder: (_, i) => StoryCard(story: list[i], heroScope: heroScope),
              ),
      ),
    );
  }
}
