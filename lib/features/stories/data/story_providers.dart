import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../../core/supabase_providers.dart';
import '../domain/story.dart';
import 'story_query.dart';
import 'story_repository.dart';

export 'story_query.dart';

// ---------------------------------------------------------------------------
// Parches optimistas: cuando alguien acompaña o guarda una historia, el cambio
// se ve al instante en todas las listas y en el detalle, sin recargar.
// ---------------------------------------------------------------------------
typedef StoryPatch = ({bool supported, bool saved, int supportsCount});

class StoryPatches extends Notifier<Map<String, StoryPatch>> {
  @override
  Map<String, StoryPatch> build() {
    ref.watch(currentUserIdProvider);
    return const {};
  }

  void set(Story s) => state = {
        ...state,
        s.id: (supported: s.supportedByMe, saved: s.savedByMe, supportsCount: s.supportsCount),
      };

  void remove(String id) {
    if (!state.containsKey(id)) return;
    state = {...state}..remove(id);
  }

  /// Datos frescos del servidor reemplazan a los parches.
  void forget(Iterable<String> ids) {
    final keys = ids.where(state.containsKey).toList();
    if (keys.isEmpty) return;
    state = {...state}..removeWhere((k, _) => keys.contains(k));
  }
}

final storyPatchesProvider =
    NotifierProvider<StoryPatches, Map<String, StoryPatch>>(StoryPatches.new);

Story applyPatch(Story s, StoryPatch? p) => p == null
    ? s
    : s.copyWith(supportedByMe: p.supported, savedByMe: p.saved, supportsCount: p.supportsCount);

// ---------------------------------------------------------------------------
// Listas paginadas
// ---------------------------------------------------------------------------
class FeedState {
  const FeedState({
    required this.stories,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });
  final List<Story> stories;
  final bool hasMore;
  final bool loadingMore;
  final Object? loadMoreError;

  FeedState copyWith({List<Story>? stories, bool? hasMore, bool? loadingMore, Object? loadMoreError}) =>
      FeedState(
        stories: stories ?? this.stories,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
        loadMoreError: loadMoreError,
      );
}

class FeedController extends AsyncNotifier<FeedState> {
  FeedController(this.query);
  final StoryQuery query;
  int _page = 0;

  StoryRepository get _repo => ref.read(storyRepositoryProvider);

  @override
  Future<FeedState> build() async {
    ref.watch(currentUserIdProvider);
    _page = 0;
    final items = await _repo.fetchFeed(query, page: 0);
    ref.read(storyPatchesProvider.notifier).forget(items.map((s) => s.id));
    return FeedState(stories: items, hasMore: items.length == StoryRepository.pageSize);
  }

  Future<void> loadMore({bool retry = false}) async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    if (current.loadMoreError != null && !retry) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await _repo.fetchFeed(query, page: _page + 1);
      _page++;
      final seen = current.stories.map((s) => s.id).toSet();
      state = AsyncData(FeedState(
        stories: [...current.stories, ...next.where((s) => !seen.contains(s.id))],
        hasMore: next.length == StoryRepository.pageSize,
      ));
    } catch (e) {
      // No se oculta el error: la lista lo muestra al final con opción de reintentar.
      state = AsyncData(current.copyWith(loadingMore: false, loadMoreError: e));
    }
  }
}

final feedProvider = AsyncNotifierProvider.autoDispose
    .family<FeedController, FeedState, StoryQuery>(FeedController.new);

/// Invalida todas las listas (tras publicar, editar o borrar).
/// Uso: `invalidateStoryLists(ref.invalidate)` desde un widget o un provider.
void invalidateStoryLists(void Function(ProviderOrFamily) invalidate) {
  invalidate(feedProvider);
  invalidate(savedStoriesProvider);
  invalidate(supportedStoriesProvider);
  invalidate(authorStoriesProvider);
}

final storyDetailProvider = FutureProvider.autoDispose.family<Story, String>((ref, id) async {
  ref.watch(currentUserIdProvider);
  final s = await ref.watch(storyRepositoryProvider).fetchById(id);
  ref.read(storyPatchesProvider.notifier).forget([s.id]);
  return s;
});

final storyUpdatesProvider =
    FutureProvider.autoDispose.family<List<StoryUpdate>, String>((ref, id) {
  return ref.watch(storyRepositoryProvider).fetchUpdates(id);
});

final savedStoriesProvider = FutureProvider.autoDispose<List<Story>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(storyRepositoryProvider).fetchSaved();
});

final supportedStoriesProvider = FutureProvider.autoDispose<List<Story>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(storyRepositoryProvider).fetchSupported();
});

final authorStoriesProvider =
    FutureProvider.autoDispose.family<List<Story>, String>((ref, authorId) {
  return ref.watch(storyRepositoryProvider).fetchByAuthor(authorId);
});

/// "Acompañar" y "Guardar" con actualización optimista y reversión si falla.
class StoryActions {
  StoryActions(this.ref);
  final Ref ref;

  StoryPatches get _patches => ref.read(storyPatchesProvider.notifier);

  Future<void> toggleSupport(Story s) async {
    final updated = s.copyWith(
      supportedByMe: !s.supportedByMe,
      supportsCount: (s.supportsCount + (s.supportedByMe ? -1 : 1)).clamp(0, 1 << 31),
    );
    _patches.set(updated);
    try {
      await ref.read(storyRepositoryProvider).setSupported(s.id, updated.supportedByMe);
      ref.invalidate(supportedStoriesProvider);
    } catch (_) {
      _patches.set(s);
      rethrow;
    }
  }

  Future<void> toggleSave(Story s) async {
    final updated = s.copyWith(savedByMe: !s.savedByMe);
    _patches.set(updated);
    try {
      await ref.read(storyRepositoryProvider).setSaved(s.id, updated.savedByMe);
      ref.invalidate(savedStoriesProvider);
    } catch (_) {
      _patches.set(s);
      rethrow;
    }
  }
}

final storyActionsProvider = Provider((ref) => StoryActions(ref));
