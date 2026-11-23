import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_providers.dart';
import '../domain/story.dart';
import 'story_repository.dart';

class FeedFilter {
  const FeedFilter({this.category, this.search = ''});
  final StoryCategory? category;
  final String search;
}

class FeedFilterNotifier extends Notifier<FeedFilter> {
  @override
  FeedFilter build() => const FeedFilter();

  void setCategory(StoryCategory? c) => state = FeedFilter(category: c, search: state.search);
  void setSearch(String s) => state = FeedFilter(category: state.category, search: s);
}

final feedFilterProvider = NotifierProvider<FeedFilterNotifier, FeedFilter>(FeedFilterNotifier.new);

class FeedState {
  const FeedState({required this.stories, required this.hasMore, this.loadingMore = false});
  final List<Story> stories;
  final bool hasMore;
  final bool loadingMore;

  FeedState copyWith({List<Story>? stories, bool? hasMore, bool? loadingMore}) => FeedState(
        stories: stories ?? this.stories,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}

/// Feed paginado. Se reconstruye al cambiar filtros o usuario.
class FeedController extends AsyncNotifier<FeedState> {
  int _page = 0;

  @override
  Future<FeedState> build() async {
    ref.watch(currentUserIdProvider);
    final filter = ref.watch(feedFilterProvider);
    _page = 0;
    final items = await ref
        .read(storyRepositoryProvider)
        .fetchFeed(page: 0, category: filter.category, search: filter.search);
    return FeedState(stories: items, hasMore: items.length == StoryRepository.pageSize);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final filter = ref.read(feedFilterProvider);
      final next = await ref
          .read(storyRepositoryProvider)
          .fetchFeed(page: _page + 1, category: filter.category, search: filter.search);
      _page++;
      final seen = current.stories.map((s) => s.id).toSet();
      state = AsyncData(FeedState(
        stories: [...current.stories, ...next.where((s) => !seen.contains(s.id))],
        hasMore: next.length == StoryRepository.pageSize,
      ));
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }

  /// Actualización optimista local de una historia (apoyo / guardado).
  void patch(Story updated) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      stories: [for (final s in current.stories) s.id == updated.id ? updated : s],
    ));
  }
}

final feedProvider = AsyncNotifierProvider<FeedController, FeedState>(FeedController.new);

final storyDetailProvider = FutureProvider.autoDispose.family<Story, String>((ref, id) {
  ref.watch(currentUserIdProvider);
  return ref.watch(storyRepositoryProvider).fetchById(id);
});

final storyUpdatesProvider =
    FutureProvider.autoDispose.family<List<StoryUpdate>, String>((ref, id) {
  return ref.watch(storyRepositoryProvider).fetchUpdates(id);
});

final savedStoriesProvider = FutureProvider.autoDispose<List<Story>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(storyRepositoryProvider).fetchSaved();
});

final authorStoriesProvider =
    FutureProvider.autoDispose.family<List<Story>, String>((ref, authorId) {
  return ref.watch(storyRepositoryProvider).fetchByAuthor(authorId);
});

/// Lógica compartida de "Acompañar" y "Guardar" con actualización optimista.
class StoryActions {
  StoryActions(this.ref);
  final Ref ref;

  Future<Story> toggleSupport(Story s) async {
    final updated = s.copyWith(
      supportedByMe: !s.supportedByMe,
      supportsCount: s.supportsCount + (s.supportedByMe ? -1 : 1),
    );
    ref.read(feedProvider.notifier).patch(updated);
    try {
      await ref.read(storyRepositoryProvider).setSupported(s.id, updated.supportedByMe);
      return updated;
    } catch (e) {
      ref.read(feedProvider.notifier).patch(s);
      rethrow;
    }
  }

  Future<Story> toggleSave(Story s) async {
    final updated = s.copyWith(savedByMe: !s.savedByMe);
    ref.read(feedProvider.notifier).patch(updated);
    try {
      await ref.read(storyRepositoryProvider).setSaved(s.id, updated.savedByMe);
      ref.invalidate(savedStoriesProvider);
      return updated;
    } catch (e) {
      ref.read(feedProvider.notifier).patch(s);
      rethrow;
    }
  }
}

final storyActionsProvider = Provider((ref) => StoryActions(ref));
