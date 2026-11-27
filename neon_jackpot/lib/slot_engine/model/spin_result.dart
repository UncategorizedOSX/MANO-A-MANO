/// Resultados inmutables que produce el motor. La capa visual sólo los
/// reproduce: nunca decide ni modifica un resultado.
library;

enum SpinMode { base, free }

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

  int get lineTotal => lineWins.fold(0, (a, w) => a + w.amount);
  int get total => lineTotal + scatterWin;
}

class WheelResult {
  const WheelResult({required this.segmentIndex, required this.multiplier, required this.amount});

  final int segmentIndex;
  final int multiplier;
  final int amount;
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

/// Ronda completa: giro base + giros gratis encadenados + rueda bonus.
/// Se resuelve de forma atómica (en la etapa 4, en el servidor).
class RoundResult {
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
  });

  final String machineId;
  final int configVersion;
  final int betPerLine;
  final int lines;
  final SpinOutcome base;
  final List<SpinOutcome> freeSpins;
  final WheelResult? wheel;
  final int uncappedWin;

  /// Premio pagado (con el tope x1000 aplicado).
  final int totalWin;

  int get totalBet => betPerLine * lines;
  bool get capped => totalWin < uncappedWin;
  WinTier get tier => WinTier.of(totalWin, totalBet);
  double get multiplier => totalWin / totalBet;
}
