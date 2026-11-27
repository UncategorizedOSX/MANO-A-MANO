/// Resultados inmutables que produce el motor. La capa visual sólo los
/// reproduce: nunca decide ni modifica un resultado.
library;

enum SpinMode { base, free }

List<List<int>> _pos(List<(int, int)> p) => [
  for (final (r, row) in p) [r, row],
];

class LineWin {
  const LineWin({
    required this.lineIndex,
    required this.symbolId,
    required this.count,
    required this.positions,
    required this.basePay,
    required this.multiplier,
    required this.amount,
  });

  final int lineIndex;
  final String symbolId;
  final int count;

  /// (rodillo, fila) de cada símbolo que forma el premio.
  final List<(int, int)> positions;

  /// Pago de la tabla (múltiplos de la apuesta por línea).
  final int basePay;

  /// Multiplicador total aplicado (comodín × giros gratis).
  final int multiplier;
  final int amount;

  Map<String, Object?> toJson() => {
    'line': lineIndex,
    'sym': symbolId,
    'count': count,
    'positions': _pos(positions),
    'base': basePay,
    'mult': multiplier,
    'amount': amount,
  };
}

/// Premio del símbolo expansivo en giros gratis.
class ExpansionWin {
  const ExpansionWin({required this.symbolId, required this.reels, required this.perLine, required this.amount});

  final String symbolId;

  /// Rodillos que se cubren por completo.
  final List<int> reels;
  final int perLine;
  final int amount;

  Map<String, Object?> toJson() => {'sym': symbolId, 'reels': reels, 'perLine': perLine, 'amount': amount};
}

/// Moneda visible con su valor (múltiplos de la apuesta total).
class CoinCell {
  const CoinCell({required this.reel, required this.row, required this.multiplier, this.label});

  final int reel;
  final int row;
  final int multiplier;
  final String? label;

  Map<String, Object?> toJson() => {'reel': reel, 'row': row, 'mult': multiplier, 'label': label};
}

class SpinOutcome {
  const SpinOutcome({
    required this.mode,
    required this.stops,
    required this.grid,
    required this.lineWins,
    required this.scatterCount,
    required this.scatterWin,
    required this.bonusCount,
    required this.freeSpinsAwarded,
    required this.bonusTriggered,
    this.expansion,
    this.coins = const [],
  });

  final SpinMode mode;

  /// Posición de parada de cada rodillo (índice de la fila superior en la tira).
  final List<int> stops;

  /// grid[rodillo][fila] = id de símbolo.
  final List<List<String>> grid;
  final List<LineWin> lineWins;
  final int scatterCount;
  final int scatterWin;
  final int bonusCount;
  final int freeSpinsAwarded;
  final bool bonusTriggered;
  final ExpansionWin? expansion;
  final List<CoinCell> coins;

  int get lineTotal => lineWins.fold(0, (a, w) => a + w.amount);
  int get total => lineTotal + scatterWin + (expansion?.amount ?? 0);

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'stops': stops,
    'grid': grid,
    'wins': [for (final w in lineWins) w.toJson()],
    'sc': scatterCount,
    'bo': bonusCount,
    'scatterWin': scatterWin,
    'lineTotal': lineTotal,
    'total': total,
    'fsAwarded': freeSpinsAwarded,
    'bonus': bonusTriggered,
    'expansion': expansion?.toJson(),
    'coins': [for (final c in coins) c.toJson()],
  };
}

class WheelResult {
  const WheelResult({required this.segmentIndex, required this.multiplier, required this.amount});

  final int segmentIndex;
  final int multiplier;
  final int amount;

  Map<String, Object?> toJson() => {'index': segmentIndex, 'mult': multiplier, 'amount': amount};
}

/// Un re-giro del bonus de monedas.
class HoldStep {
  const HoldStep({required this.newCoins, required this.respinsLeft});

  final List<CoinCell> newCoins;

  /// Re-giros que quedan después de este (vuelve al máximo si cayó una moneda).
  final int respinsLeft;

  Map<String, Object?> toJson() => {
    'newCoins': [for (final c in newCoins) c.toJson()],
    'left': respinsLeft,
  };
}

class HoldWinResult {
  const HoldWinResult({required this.initial, required this.steps, required this.grand, required this.amount});

  final List<CoinCell> initial;
  final List<HoldStep> steps;

  /// Se llenaron todas las casillas.
  final bool grand;
  final int amount;

  List<CoinCell> get allCoins => [...initial, for (final s in steps) ...s.newCoins];

  Map<String, Object?> toJson() => {
    'initial': [for (final c in initial) c.toJson()],
    'steps': [for (final s in steps) s.toJson()],
    'grand': grand,
    'amount': amount,
  };
}

/// Categorías de premio respecto de la apuesta total.
enum WinTier {
  none,
  partial, //    < x1  (recupera parte de la apuesta)
  even, //       x1 – x2
  small, //      x2 – x10
  medium, //     x10 – x100
  large, //      x100 – x500
  extraordinary; // x500 – x1000

  static WinTier of(int win, int totalBet) {
    if (win <= 0) return none;
    final x = win / totalBet;
    if (x < 1) return partial;
    if (x < 2) return even;
    if (x < 10) return small;
    if (x < 100) return medium;
    if (x < 500) return large;
    return extraordinary;
  }
}

/// Lo que todo tipo de ronda informa (lo usa el simulador y la UI genérica).
abstract interface class GameRound {
  int get totalBet;
  int get totalWin;
  int get uncappedWin;
  int get baseWin;
  int get freeWin;
  int get bonusWin;
  bool get freeTriggered;
  int get freePlayed;
  bool get bonusTriggered;
  Map<String, Object?> toJson();
}

extension GameRoundX on GameRound {
  bool get capped => totalWin < uncappedWin;
  WinTier get tier => WinTier.of(totalWin, totalBet);
  double get multiplier => totalWin / totalBet;
}

/// Ronda de una máquina de líneas: giro base + rueda o bonus de monedas +
/// giros gratis encadenados. Se resuelve de forma atómica.
class RoundResult implements GameRound {
  const RoundResult({
    required this.machineId,
    required this.configVersion,
    required this.betPerLine,
    required this.lines,
    required this.base,
    required this.freeSpins,
    required this.wheel,
    required this.uncappedWin,
    required this.totalWin,
    this.holdWin,
    this.expandingSymbol,
    this.nudgesAwarded = 0,
    this.holdOffered = false,
    this.held = const [],
  });

  final String machineId;
  final int configVersion;
  final int betPerLine;
  final int lines;
  final SpinOutcome base;
  final List<SpinOutcome> freeSpins;
  final WheelResult? wheel;
  final HoldWinResult? holdWin;

  /// Símbolo expansivo elegido para los giros gratis de esta ronda.
  final String? expandingSymbol;

  /// Avances otorgados (sólo tras una jugada sin premio).
  final int nudgesAwarded;

  /// Se ofrece RETENER para la próxima jugada.
  final bool holdOffered;

  /// Rodillos que se retuvieron en esta jugada.
  final List<bool> held;

  @override
  final int uncappedWin;

  /// Premio pagado (con el tope x1000 aplicado).
  @override
  final int totalWin;

  @override
  int get totalBet => betPerLine * lines;
  @override
  int get baseWin => base.total;
  @override
  int get freeWin => freeSpins.fold(0, (a, s) => a + s.total);
  @override
  int get bonusWin => (wheel?.amount ?? 0) + (holdWin?.amount ?? 0);
  @override
  bool get freeTriggered => base.freeSpinsAwarded > 0;
  @override
  int get freePlayed => freeSpins.length;
  @override
  bool get bonusTriggered => wheel != null || holdWin != null;

  RoundResult copyWith({SpinOutcome? base, int? uncappedWin, int? totalWin}) => RoundResult(
    machineId: machineId,
    configVersion: configVersion,
    betPerLine: betPerLine,
    lines: lines,
    base: base ?? this.base,
    freeSpins: freeSpins,
    wheel: wheel,
    uncappedWin: uncappedWin ?? this.uncappedWin,
    totalWin: totalWin ?? this.totalWin,
    holdWin: holdWin,
    expandingSymbol: expandingSymbol,
    nudgesAwarded: nudgesAwarded,
    holdOffered: holdOffered,
    held: held,
  );

  @override
  Map<String, Object?> toJson() => {
    'type': 'lines',
    'bpl': betPerLine,
    'lines': lines,
    'totalBet': totalBet,
    'base': base.toJson(),
    'wheel': wheel?.toJson(),
    'hold': holdWin?.toJson(),
    'free': [for (final s in freeSpins) s.toJson()],
    'expanding': expandingSymbol,
    'nudges': nudgesAwarded,
    'holdOffered': holdOffered,
    'held': held,
    'uncapped': uncappedWin,
    'total': totalWin,
    'capped': totalWin < uncappedWin,
  };
}

/// Premio por formas: símbolo en rodillos consecutivos desde la izquierda.
class WaysWin {
  const WaysWin({
    required this.symbolId,
    required this.reels,
    required this.ways,
    required this.basePay,
    required this.multiplier,
    required this.amount,
    required this.positions,
  });

  final String symbolId;
  final int reels;
  final int ways;
  final int basePay;
  final int multiplier;
  final int amount;
  final List<(int, int)> positions;

  Map<String, Object?> toJson() => {
    'sym': symbolId,
    'reels': reels,
    'ways': ways,
    'base': basePay,
    'mult': multiplier,
    'amount': amount,
    'positions': _pos(positions),
  };
}

/// Un paso de cascada: la grilla, los premios que forma y el multiplicador.
class Cascade {
  const Cascade({required this.grid, required this.wins, required this.multiplier});

  final List<List<String>> grid;
  final List<WaysWin> wins;
  final int multiplier;

  int get total => wins.fold(0, (a, w) => a + w.amount);

  Map<String, Object?> toJson() => {
    'grid': grid,
    'wins': [for (final w in wins) w.toJson()],
    'mult': multiplier,
    'total': total,
  };
}

class WaysSpin {
  const WaysSpin({
    required this.mode,
    required this.heights,
    required this.stops,
    required this.cascades,
    required this.scatterCount,
    required this.freeSpinsAwarded,
  });

  final SpinMode mode;
  final List<int> heights;
  final List<int> stops;

  /// El último paso siempre es la grilla final sin premios.
  final List<Cascade> cascades;
  final int scatterCount;
  final int freeSpinsAwarded;

  int get total => cascades.fold(0, (a, c) => a + c.total);
  int get waysCount => heights.fold(1, (a, h) => a * h);

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'heights': heights,
    'stops': stops,
    'cascades': [for (final c in cascades) c.toJson()],
    'sc': scatterCount,
    'fsAwarded': freeSpinsAwarded,
    'ways': waysCount,
    'total': total,
  };
}

class WaysRound implements GameRound {
  const WaysRound({
    required this.coin,
    required this.betMultiplier,
    required this.base,
    required this.freeSpins,
    required this.uncappedWin,
    required this.totalWin,
  });

  final int coin;
  final int betMultiplier;
  final WaysSpin base;
  final List<WaysSpin> freeSpins;
  @override
  final int uncappedWin;
  @override
  final int totalWin;

  @override
  int get totalBet => coin * betMultiplier;
  @override
  int get baseWin => base.total;
  @override
  int get freeWin => freeSpins.fold(0, (a, s) => a + s.total);
  @override
  int get bonusWin => 0;
  @override
  bool get freeTriggered => base.freeSpinsAwarded > 0;
  @override
  int get freePlayed => freeSpins.length;
  @override
  bool get bonusTriggered => false;

  @override
  Map<String, Object?> toJson() => {
    'type': 'ways',
    'coin': coin,
    'totalBet': totalBet,
    'base': base.toJson(),
    'free': [for (final s in freeSpins) s.toJson()],
    'uncapped': uncappedWin,
    'total': totalWin,
    'capped': totalWin < uncappedWin,
  };
}
