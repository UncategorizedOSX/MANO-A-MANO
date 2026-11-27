/// Tipos de símbolo que entiende el motor.
enum SymbolKind { regular, wild, scatter, bonus }

/// Símbolo matemático (sin información visual: el arte vive en la capa de
/// presentación de cada máquina y se asocia por [id]).
class SlotSymbol {
  const SlotSymbol({required this.id, required this.name, required this.kind});

  final String id;
  final String name;
  final SymbolKind kind;

  factory SlotSymbol.fromJson(Map<String, dynamic> json) => SlotSymbol(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: SymbolKind.values.byName(json['kind'] as String? ?? 'regular'),
  );

  bool get isWild => kind == SymbolKind.wild;
  bool get isScatter => kind == SymbolKind.scatter;
  bool get isBonus => kind == SymbolKind.bonus;
}
