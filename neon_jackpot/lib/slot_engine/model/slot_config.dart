import 'features.dart';
import 'slot_symbol.dart';

export 'features.dart';

/// Configuración matemática completa de una tragamonedas.
///
/// Se carga desde `assets/machines/<id>/math.json`. Es el único lugar donde
/// se definen probabilidades y premios: el motor no tiene valores fijos.
/// El mismo JSON lo usará el servidor (etapa 4) para resolver las jugadas.
class SlotConfig {
  SlotConfig({
    required this.id,
    required this.name,
    required this.version,
    required this.reels,
    required this.rows,
    required this.symbols,
    required this.baseStrips,
    required this.freeStrips,
    required this.paylines,
    required this.pays,
    required this.scatterPays,
    this.groupPays = const [],
    required this.freeSpins,
    required this.bonus,
    required this.maxWinMultiplier,
    required this.betPerLineLevels,
    required this.defaultLines,
    this.type = 'lines',
    this.holdWin,
    this.holdNudge,
    this.ways,
  }) : _byId = {for (final s in symbols) s.id: s} {
    _validate();
  }

  final String id;
  final String name;
  final int version;
  final int reels;
  final int rows;
  final List<SlotSymbol> symbols;

  /// Tiras de rodillo del juego base y de los giros gratis (ya expandidas).
  final List<List<String>> baseStrips;
  final List<List<String>> freeStrips;

  /// Cada línea: fila (0..rows-1) que usa en cada rodillo.
  final List<List<int>> paylines;

  /// Pagos de línea en múltiplos de la apuesta por línea: símbolo → {cantidad → pago}.
  final Map<String, Map<int, int>> pays;

  /// Pagos de scatter en múltiplos de la apuesta TOTAL: cantidad → pago.
  final Map<int, int> scatterPays;

  /// Multiplicador de una línea ganadora que contiene al menos un comodín.
  /// Pagos mixtos ("cualquier BAR"): se aplican si la línea no tiene un
  /// premio mejor y todos sus símbolos pertenecen al grupo (o son comodines).
  final List<GroupPay> groupPays;

  /// Opcionales: una máquina clásica puede no tener giros gratis ni rueda.
  final FreeSpinsConfig? freeSpins;
  final BonusWheelConfig? bonus;

  /// Tope de premio por ronda, en múltiplos de la apuesta total (x1000).
  final int maxWinMultiplier;
  final List<int> betPerLineLevels;
  final int defaultLines;

  /// "lines" (líneas de pago) o "ways" (formas por adyacencia + cascadas).
  final String type;
  final HoldWinConfig? holdWin;
  final HoldNudgeConfig? holdNudge;
  final WaysConfig? ways;

  final Map<String, SlotSymbol> _byId;

  SlotSymbol symbol(String id) => _byId[id]!;
  bool get isWays => type == 'ways';

  /// En máquinas de formas, "líneas" es el multiplicador fijo de la ficha.
  int get maxLines => isWays ? ways!.betMultiplier : paylines.length;

  factory SlotConfig.fromJson(Map<String, dynamic> json) {
    final symbols = (json['symbols'] as List).map((e) => SlotSymbol.fromJson(e as Map<String, dynamic>)).toList();
    final order = symbols.map((s) => s.id).toList();
    final stacks = (json['stacks'] as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(k, v as int));
    List<List<String>> strips(String key) => (json[key] as List)
        .map(
          (reel) => StripBuilder.build(
            (reel as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int)),
            order,
            stacks: stacks,
          ),
        )
        .toList();

    return SlotConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      version: json['version'] as int,
      reels: json['reels'] as int,
      rows: json['rows'] as int,
      symbols: symbols,
      baseStrips: strips('baseReelCounts'),
      freeStrips: json['freeReelCounts'] == null ? strips('baseReelCounts') : strips('freeReelCounts'),
      paylines: (json['paylines'] as List? ?? const []).map((l) => (l as List).cast<int>().toList()).toList(),
      pays: (json['pays'] as Map<String, dynamic>).map(
        (sym, table) => MapEntry(sym, (table as Map<String, dynamic>).map((n, p) => MapEntry(int.parse(n), p as int))),
      ),
      scatterPays: (json['scatterPays'] as Map<String, dynamic>? ?? const {}).map(
        (n, p) => MapEntry(int.parse(n), p as int),
      ),
      groupPays: [
        for (final g in (json['groupPays'] as List? ?? const [])) GroupPay.fromJson(g as Map<String, dynamic>),
      ],
      freeSpins: json['freeSpins'] == null ? null : FreeSpinsConfig.fromJson(json['freeSpins'] as Map<String, dynamic>),
      bonus: json['bonus'] == null ? null : BonusWheelConfig.fromJson(json['bonus'] as Map<String, dynamic>),
      maxWinMultiplier: json['maxWinMultiplier'] as int,
      betPerLineLevels: (json['betPerLineLevels'] as List).cast<int>().toList(),
      defaultLines: json['defaultLines'] as int,
      type: json['type'] as String? ?? 'lines',
      holdWin: json['holdWin'] == null ? null : HoldWinConfig.fromJson(json['holdWin'] as Map<String, dynamic>),
      holdNudge: json['holdNudge'] == null ? null : HoldNudgeConfig.fromJson(json['holdNudge'] as Map<String, dynamic>),
      ways: json['ways'] == null ? null : WaysConfig.fromJson(json['ways'] as Map<String, dynamic>),
    );
  }

  void _validate() {
    void check(bool ok, String msg) {
      if (!ok) throw FormatException('[$id] $msg');
    }

    check(baseStrips.length == reels && freeStrips.length == reels, 'debe haber una tira por rodillo');
    for (final strip in [...baseStrips, ...freeStrips]) {
      check(strip.length >= (isWays ? ways!.maxRows : rows), 'tira más corta que la ventana');
      check(strip.every(_byId.containsKey), 'símbolo desconocido en tira');
    }
    for (final line in paylines) {
      check(line.length == reels && line.every((r) => r >= 0 && r < rows), 'línea de pago inválida: $line');
    }
    check(pays.keys.every(_byId.containsKey), 'símbolo desconocido en pagos');
    for (final g in groupPays) {
      check(g.symbols.every(_byId.containsKey), 'símbolo desconocido en grupo ${g.name}');
    }
    check(defaultLines >= 1 && defaultLines <= maxLines, 'defaultLines fuera de rango');
    check(isWays == (ways != null), 'type "ways" requiere la sección ways');
    if (ways != null) {
      check(
        ways!.heightWeights.length == ways!.maxRows - ways!.minRows + 1,
        'heightWeights no coincide con las alturas',
      );
    }
    if (holdWin != null) check(_byId[holdWin!.coinSymbol]?.isCoin ?? false, 'coinSymbol debe ser kind "coin"');
    final exp = freeSpins?.expanding;
    if (exp != null) check(exp.candidates.every((c) => pays.containsKey(c.value)), 'símbolo expansivo sin pagos');
    check(maxWinMultiplier > 0, 'maxWinMultiplier inválido');
    check(betPerLineLevels.isNotEmpty && betPerLineLevels.every((b) => b > 0), 'niveles de apuesta inválidos');
  }
}

class GroupPay {
  const GroupPay({required this.name, required this.symbols, required this.pays});

  final String name;
  final Set<String> symbols;

  /// Cantidad en línea (desde la izquierda) → pago en múltiplos de la apuesta por línea.
  final Map<int, int> pays;

  factory GroupPay.fromJson(Map<String, dynamic> json) => GroupPay(
    name: json['name'] as String,
    symbols: (json['symbols'] as List).cast<String>().toSet(),
    pays: (json['pays'] as Map<String, dynamic>).map((n, p) => MapEntry(int.parse(n), p as int)),
  );
}

class FreeSpinsConfig {
  const FreeSpinsConfig({
    required this.awards,
    required this.multiplier,
    required this.maxSpins,
    this.retrigger,
    this.expanding,
  });

  /// Giros extra por scatters durante los giros gratis (si no se indica, se usa [awards]).
  final Map<int, int>? retrigger;
  final ExpandingConfig? expanding;

  /// Cantidad de scatters → giros gratis otorgados (también para retrigger).
  final Map<int, int> awards;

  /// Multiplicador aplicado a todos los premios durante los giros gratis.
  final int multiplier;

  /// Límite duro de giros gratis por ronda.
  final int maxSpins;

  int get minScatters => awards.keys.reduce((a, b) => a < b ? a : b);

  factory FreeSpinsConfig.fromJson(Map<String, dynamic> json) => FreeSpinsConfig(
    awards: (json['awards'] as Map<String, dynamic>).map((n, s) => MapEntry(int.parse(n), s as int)),
    multiplier: json['multiplier'] as int,
    maxSpins: json['maxSpins'] as int,
    retrigger: json['retrigger'] == null ? null : intMap(json['retrigger']),
    expanding: json['expanding'] == null ? null : ExpandingConfig.fromJson(json['expanding'] as List),
  );
}

class WheelSegment {
  const WheelSegment({required this.multiplier, required this.weight});

  /// Premio en múltiplos de la apuesta total.
  final int multiplier;
  final int weight;
}

/// Rueda BONUS: el premio que se ve en la rueda es exactamente el que se paga.
class BonusWheelConfig {
  const BonusWheelConfig({required this.triggerCount, required this.segments});

  final int triggerCount;
  final List<WheelSegment> segments;

  int get totalWeight => segments.fold(0, (a, s) => a + s.weight);

  double get expectedMultiplier => segments.fold(0.0, (a, s) => a + s.multiplier * s.weight) / totalWeight;

  factory BonusWheelConfig.fromJson(Map<String, dynamic> json) => BonusWheelConfig(
    triggerCount: json['triggerCount'] as int,
    segments: (json['segments'] as List)
        .map(
          (e) => WheelSegment(multiplier: (e as Map<String, dynamic>)['multiplier'] as int, weight: e['weight'] as int),
        )
        .toList(),
  );
}

/// Expande "cantidad de cada símbolo por rodillo" a una tira concreta con un
/// algoritmo determinista y documentado: cada símbolo se reparte de forma
/// uniforme a lo largo de la tira (posición ideal (k+0.5)·N/c). Así los
/// diseñadores editan cantidades y cualquier implementación (cliente,
/// servidor, auditoría) obtiene exactamente la misma tira.
///
/// `stacks`: símbolos que aparecen en bloques consecutivos (p. ej. monedas de
/// a 2). Se reparten los bloques y luego se expanden.
class StripBuilder {
  static List<String> build(Map<String, int> counts, List<String> order, {Map<String, int> stacks = const {}}) {
    if (stacks.isNotEmpty) {
      final units = {for (final e in counts.entries) e.key: e.value ~/ (stacks[e.key] ?? 1)};
      return [for (final id in build(units, order)) ...List.filled(stacks[id] ?? 1, id)];
    }
    final total = counts.values.fold(0, (a, b) => a + b);
    final slots = <(double, int, String)>[];
    for (final (index, id) in order.indexed) {
      final c = counts[id] ?? 0;
      for (var k = 0; k < c; k++) {
        slots.add(((k + 0.5) * total / c + index * 1e-6, index, id));
      }
    }
    for (final id in counts.keys) {
      if (!order.contains(id)) {
        throw FormatException('símbolo desconocido en tira: $id');
      }
    }
    slots.sort((a, b) {
      final byPos = a.$1.compareTo(b.$1);
      return byPos != 0 ? byPos : a.$2.compareTo(b.$2);
    });
    return [for (final s in slots) s.$3];
  }
}
