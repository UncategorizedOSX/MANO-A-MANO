import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../domain/story.dart';
import 'widgets/story_lists.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/brand/illustration.dart';

/// Explorar: búsqueda, categorías y orden.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  StoryQuery _query = const StoryQuery();

  @override
  void dispose() {
    _search.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => setState(() => _query = _query.copyWith(search: v)),
    );
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<StorySort>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Ordenar historias', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            RadioGroup<StorySort>(
              groupValue: _query.sort,
              onChanged: (v) => Navigator.pop(ctx, v),
              child: Column(
                children: [
                  for (final s in StorySort.values)
                    RadioListTile<StorySort>(value: s, secondary: Icon(s.icon), title: Text(s.label)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: Text(
                'La urgencia la declara cada persona. Que una historia tenga más apoyo '
                'no significa que sea más verdadera ni más importante.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => _query = _query.copyWith(sort: picked));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorar'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(132),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: _onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Buscar por palabras',
                    prefixIcon: const Icon(AppIcons.search),
                    isDense: true,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Borrar búsqueda',
                            icon: const Icon(AppIcons.close),
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = _query.copyWith(search: ''));
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: const Text('Todas'),
                        selected: _query.category == null,
                        onSelected: (_) => setState(() => _query = _query.copyWith(clearCategory: true)),
                      ),
                    ),
                    for (final c in StoryCategory.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          avatar: Icon(c.icon, size: 16),
                          label: Text(c.label),
                          selected: _query.category == c,
                          onSelected: (_) => setState(() => _query = _query.copyWith(category: c)),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 16, 4),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: _pickSort,
                      icon: Icon(_query.sort.icon, size: 20),
                      label: Text(_query.sort.label),
                    ),
                    const Icon(AppIcons.expand, size: 18),
                    const Spacer(),
                    if (_query.isFiltered)
                      TextButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = const StoryQuery());
                        },
                        child: const Text('Limpiar'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: PagedStoryList(
        key: ValueKey(_query.hashCode),
        query: _query,
        empty: EmptyState(
          illustration: Illustration.busqueda,
          title: 'No encontramos historias con estos filtros',
          message: _query.sort == StorySort.needsFunding
              ? 'No hay historias que estén pidiendo colaboración económica con estos filtros.'
              : 'Probá con otra categoría o con otras palabras.',
        ),
      ),
    );
  }
}
