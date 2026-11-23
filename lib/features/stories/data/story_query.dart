import '../domain/story.dart';

/// Parámetros de una lista de historias. Inmutable y comparable: se usa como
/// clave de provider, así cada combinación de filtros tiene su propia caché.
class StoryQuery {
  const StoryQuery({this.category, this.search = '', this.sort = StorySort.recent});

  final StoryCategory? category;
  final String search;
  final StorySort sort;

  static const home = StoryQuery();

  bool get isFiltered => category != null || search.trim().isNotEmpty || sort != StorySort.recent;

  StoryQuery copyWith({StoryCategory? category, bool clearCategory = false, String? search, StorySort? sort}) =>
      StoryQuery(
        category: clearCategory ? null : (category ?? this.category),
        search: search ?? this.search,
        sort: sort ?? this.sort,
      );

  @override
  bool operator ==(Object other) =>
      other is StoryQuery && other.category == category && other.search == search && other.sort == sort;

  @override
  int get hashCode => Object.hash(category, search, sort);
}
