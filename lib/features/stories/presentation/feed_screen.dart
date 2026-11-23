import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../domain/story.dart';
import 'story_card.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  Timer? _debounce;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 600) {
        ref.read(feedProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400),
        () => ref.read(feedFilterProvider.notifier).setSearch(v));
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    final filter = ref.watch(feedFilterProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                onChanged: _onSearch,
                decoration: const InputDecoration(
                  hintText: 'Buscar historias…',
                  border: InputBorder.none,
                  filled: false,
                ),
              )
            : Row(children: [
                Icon(Icons.handshake_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('MANO A MANO',
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              ]),
        actions: [
          IconButton(
            tooltip: _searching ? 'Cerrar búsqueda' : 'Buscar',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() => _searching = !_searching);
              if (!_searching) {
                _search.clear();
                ref.read(feedFilterProvider.notifier).setSearch('');
              }
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: const Text('Todas'),
                    selected: filter.category == null,
                    onSelected: (_) => ref.read(feedFilterProvider.notifier).setCategory(null),
                  ),
                ),
                for (final c in StoryCategory.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      avatar: Icon(c.icon, size: 16),
                      label: Text(c.label),
                      selected: filter.category == c,
                      onSelected: (_) => ref.read(feedFilterProvider.notifier).setCategory(c),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(feedProvider.future),
        child: feed.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            const SizedBox(height: 80),
            ErrorView(error: e, onRetry: () => ref.invalidate(feedProvider)),
          ]),
          data: (state) {
            if (state.stories.isEmpty) {
              return ListView(children: [
                const SizedBox(height: 60),
                EmptyState(
                  icon: Icons.auto_stories_outlined,
                  title: filter.search.isNotEmpty || filter.category != null
                      ? 'No encontramos historias con ese filtro'
                      : 'Todavía no hay historias',
                  message: 'Cada historia empieza con alguien que se anima a contarla.',
                  action: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: () => context.push('/create'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Contar mi historia'),
                  ),
                ),
              ]);
            }
            return ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 8, bottom: 96),
              itemCount: state.stories.length + 1,
              itemBuilder: (context, i) {
                if (i == state.stories.length) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: state.hasMore
                          ? const CircularProgressIndicator()
                          : Text('Eso es todo por ahora 💛',
                              style: theme.textTheme.bodySmall),
                    ),
                  );
                }
                return StoryCard(story: state.stories[i]);
              },
            );
          },
        ),
      ),
    );
  }
}
