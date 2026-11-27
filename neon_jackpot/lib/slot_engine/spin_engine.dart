import 'model/slot_config.dart';
import 'model/slot_symbol.dart';
import 'model/spin_result.dart';
import 'rng.dart';

/// Motor reutilizable: cualquier máquina definida por un [SlotConfig] se
/// juega con este código. No contiene animaciones, sonidos ni estado de UI.
class SpinEngine {
  SpinEngine(this.config);

  final SlotConfig config;

  /// Resuelve una ronda completa. Lanza [ArgumentError] si la apuesta no es
  /// un nivel válido de la máquina.
  RoundResult playRound({required int betPerLine, required int lines, required SlotRng rng}) {
    if (!config.betPerLineLevels.contains(betPerLine)) {
      throw ArgumentError.value(betPerLine, 'betPerLine', 'nivel no permitido');
    }
    if (lines < 1 || lines > config.maxLines) {
      throw ArgumentError.value(lines, 'lines');
    }
    final totalBet = betPerLine * lines;
    final cap = totalBet * config.maxWinMultiplier;

    final base = _spin(SpinMode.base, betPerLine, lines, rng);
    var uncapped = base.total;

    WheelResult? wheel;
    if (base.bonusTriggered) {
      wheel = _spinWheel(totalBet, rng);
      uncapped += wheel.amount;
    }

    final free = <SpinOutcome>[];
    var remaining = base.freeSpinsAwarded;
    // Si se alcanza el tope, la ronda termina (se informa como MAX WIN).
    while (remaining > 0 && free.length < (config.freeSpins?.maxSpins ?? 0) && uncapped < cap) {
      remaining--;
      final s = _spin(SpinMode.free, betPerLine, lines, rng);
      free.add(s);
      uncapped += s.total;
      remaining += s.freeSpinsAwarded;
    }

    return RoundResult(
      machineId: config.id,
      configVersion: config.version,
      betPerLine: betPerLine,
      lines: lines,
      base: base,
      freeSpins: free,
      wheel: wheel,
      uncappedWin: uncapped,
      totalWin: uncapped > cap ? cap : uncapped,
    );
  }

  SpinOutcome _spin(SpinMode mode, int betPerLine, int lines, SlotRng rng) {
    final strips = mode == SpinMode.base ? config.baseStrips : config.freeStrips;
    final stops = [for (final s in strips) rng.nextInt(s.length)];
    return evaluate(mode: mode, stops: stops, betPerLine: betPerLine, lines: lines);
  }

  WheelResult _spinWheel(int totalBet, SlotRng rng) {
    final w = config.bonus!;
    var r = rng.nextInt(w.totalWeight);
    for (final (i, seg) in w.segments.indexed) {
      if (r < seg.weight) {
        return WheelResult(segmentIndex: i, multiplier: seg.multiplier, amount: seg.multiplier * totalBet);
      }
      r -= seg.weight;
    }
    throw StateError('rueda sin segmentos');
  }

  /// Evaluación determinista de una posición de rodillos. Es pública para
  /// poder verificarla con vectores de prueba compartidos con el servidor.
  SpinOutcome evaluate({
    required SpinMode mode,
    required List<int> stops,
    required int betPerLine,
    required int lines,
  }) {
    final strips = mode == SpinMode.base ? config.baseStrips : config.freeStrips;
    final grid = [
      for (var r = 0; r < config.reels; r++)
        [for (var row = 0; row < config.rows; row++) strips[r][(stops[r] + row) % strips[r].length]],
    ];
    final modeMult = mode == SpinMode.free ? (config.freeSpins?.multiplier ?? 1) : 1;
    final totalBet = betPerLine * lines;

    final lineWins = <LineWin>[];
    for (var li = 0; li < lines; li++) {
      final win = _evaluateLine(li, grid, betPerLine, modeMult);
      if (win != null) lineWins.add(win);
    }

    var scatters = 0, bonuses = 0;
    for (final reel in grid) {
      for (final id in reel) {
        final kind = config.symbol(id).kind;
        if (kind == SymbolKind.scatter) scatters++;
        if (kind == SymbolKind.bonus) bonuses++;
      }
    }
    final scatterWin = (config.scatterPays[scatters] ?? 0) * totalBet * modeMult;
    final awarded = config.freeSpins?.awards[scatters] ?? 0;

    return SpinOutcome(
      mode: mode,
      stops: List.unmodifiable(stops),
      grid: grid,
      lineWins: lineWins,
      scatterCount: scatters,
      scatterWin: scatterWin,
      bonusCount: bonuses,
      freeSpinsAwarded: awarded,
      // La rueda sólo se activa en el juego base.
      bonusTriggered: mode == SpinMode.base && config.bonus != null && bonuses >= config.bonus!.triggerCount,
    );
  }

  /// Regla de línea: de izquierda a derecha, rodillos consecutivos.
  /// - El comodín sustituye símbolos regulares y multiplica la línea por su
  ///   `multiplier` (varios comodines se multiplican entre sí).
  /// - Si la línea empieza con comodines se compara también "sólo comodines"
  ///   (pagan según `pays` del comodín, sin multiplicar) y se toma el mayor.
  /// - Si no hay premio mejor, se prueban los pagos mixtos (`groupPays`).
  LineWin? _evaluateLine(int li, List<List<String>> grid, int betPerLine, int modeMult) {
    final line = config.paylines[li];
    final ids = [for (var r = 0; r < config.reels; r++) grid[r][line[r]]];
    SlotSymbol sym(int r) => config.symbol(ids[r]);
    int payOf(String? id, int n) => id == null ? 0 : (config.pays[id]?[n] ?? 0);

    // Candidatos: (símbolo, cantidad, pago base, multiplicador de comodín).
    final candidates = <(String, int, int, int)>[];

    var wildRun = 0;
    while (wildRun < ids.length && sym(wildRun).isWild) {
      wildRun++;
    }
    if (wildRun > 0) candidates.add((ids[0], wildRun, payOf(ids[0], wildRun), 1));

    if (wildRun < ids.length && sym(wildRun).kind == SymbolKind.regular) {
      final target = ids[wildRun];
      var run = 0, mult = 1;
      while (run < ids.length && (ids[run] == target || sym(run).isWild)) {
        if (sym(run).isWild) mult *= sym(run).multiplier;
        run++;
      }
      candidates.add((target, run, payOf(target, run), mult));

      for (final g in config.groupPays) {
        var gRun = 0, gMult = 1;
        while (gRun < ids.length && (g.symbols.contains(ids[gRun]) || sym(gRun).isWild)) {
          if (sym(gRun).isWild) gMult *= sym(gRun).multiplier;
          gRun++;
        }
        candidates.add((g.name, gRun, g.pays[gRun] ?? 0, gMult));
      }
    }

    (String, int, int, int)? best;
    for (final c in candidates) {
      if (c.$3 > 0 && (best == null || c.$3 * c.$4 > best.$3 * best.$4)) best = c;
    }
    if (best == null) return null;
    final (id, count, basePay, wildMult) = best;
    final mult = wildMult * modeMult;
    return LineWin(
      lineIndex: li,
      symbolId: id,
      count: count,
      positions: [for (var r = 0; r < count; r++) (r, line[r])],
      basePay: basePay,
      multiplier: mult,
      amount: basePay * mult * betPerLine,
    );
  }
}
