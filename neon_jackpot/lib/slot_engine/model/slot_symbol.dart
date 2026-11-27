/// Tipos de símbolo que entiende el motor.
enum SymbolKind { regular, wild, scatter, bonus, coin }

/// Símbolo matemático (sin información visual: el arte vive en la capa de
/// presentación de cada máquina y se asocia por [id]).
class SlotSymbol {
  const SlotSymbol({required this.id, required this.name, required this.kind, this.multiplier = 1});

  final String id;
  final String name;
  final SymbolKind kind;

  /// Sólo comodines: multiplica la línea en la que participa. Varios
  /// comodines en la misma línea se multiplican entre sí (x2 · x3 = x6).
  final int multiplier;

  factory SlotSymbol.fromJson(Map<String, dynamic> json) => SlotSymbol(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: SymbolKind.values.byName(json['kind'] as String? ?? 'regular'),
    multiplier: json['multiplier'] as int? ?? 1,
  );

  bool get isWild => kind == SymbolKind.wild;
  bool get isScatter => kind == SymbolKind.scatter;
  bool get isBonus => kind == SymbolKind.bonus;
  bool get isCoin => kind == SymbolKind.coin;
}
