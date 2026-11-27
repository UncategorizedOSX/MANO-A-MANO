import 'model/slot_config.dart';
import 'model/slot_symbol.dart';
import 'model/spin_result.dart';
import 'rng.dart';
import 'ways_engine.dart';

/// Punto de entrada común: elige el motor según el tipo de máquina.
abstract interface class GameEngine {
  SlotConfig get config;

  /// [bet] es la apuesta por línea (o la ficha en máquinas de formas) y
  /// [lines] las líneas jugadas (en formas, el multiplicador fijo).
  GameRound play({required int bet, required int lines, required SlotRng rng});

  factory GameEngine.of(SlotConfig config) => config.isWays ? WaysEngine(config) : SpinEngine(config);
}

T pickWeighted<T>(List<Weighted<T>> items, SlotRng rng) {
  var r = rng.nextInt(items.fold(0, (a, i) => a + i.weight));
  for (final i in items) {
    if (r < i.weight) return i.value;
    r -= i.weight;
  }
  throw StateError('lista ponderada vacía');
}

/// Motor de máquinas de líneas. No contiene animaciones, sonidos ni estado
/// de UI: toda decisión aleatoria pasa por [SlotRng].
class SpinEngine implements GameEngine {
  SpinEngine(this.config);

  @override
  final SlotConfig config;

  @override
  GameRound play({required int bet, required int lines, required SlotRng rng}) =>
      playRound(betPerLine: bet, lines: lines, rng: rng);

  void _validateBet(int betPerLine, int lines) {
    if (!config.betPerLineLevels.contains(betPerLine)) {
      throw ArgumentError.value(betPerLine, 'betPerLine', 'nivel no permitido');
    }
    if (lines < 1 || lines > config.maxLines) throw ArgumentError.value(lines, 'lines');
  }

  /// Resuelve una ronda completa.
  ///
  /// [held]/[heldStops]: rodillos retenidos (sólo si la jugada anterior
  /// ofreció RETENER; lo valida quien guarda el estado, p. ej. el servidor).
  RoundResult playRound({
    required int betPerLine,
    required int lines,
    required SlotRng rng,
    List<bool>? held,
    List<int>? heldStops,
  }) {
    _validateBet(betPerLine, lines);
    if (held != null && (heldStops == null || held.length != config.reels || heldStops.length != config.reels)) {
      throw ArgumentError('retención inválida');
    }
    final totalBet = betPerLine * lines;
    final cap = totalBet * config.maxWinMultiplier;

    final stops = [
      for (var r = 0; r < config.reels; r++)
        (held?[r] ?? false) ? heldStops![r] % config.baseStrips[r].length : rng.nextInt(config.baseStrips[r].length),
    ];
    var base = evaluate(mode: SpinMode.base, stops: stops, betPerLine: betPerLine, lines: lines);
    if (config.holdWin != null) base = _withCoins(base, rng);
    var uncapped = base.total;

    WheelResult? wheel;
    if (base.bonusTriggered) {
      wheel = _spinWheel(totalBet, rng);
      uncapped += wheel.amount;
    }

    HoldWinResult? hold;
    final hw = config.holdWin;
    if (hw != null && base.coins.length >= hw.triggerCount) {
      hold = _playHoldWin(base.coins, totalBet, rng);
      uncapped += hold.amount;
    }

    final fs = config.freeSpins;
    String? expanding;
    final free = <SpinOutcome>[];
    if (fs != null && base.freeSpinsAwarded > 0) {
      if (fs.expanding != null) expanding = pickWeighted(fs.expanding!.candidates, rng);
      var remaining = base.freeSpinsAwarded;
      // Si se alcanza el tope, la ronda termina (se informa como PREMIO MÁXIMO).
      while (remaining > 0 && free.length < fs.maxSpins && uncapped < cap) {
        remaining--;
        final s = evaluate(
          mode: SpinMode.free,
          stops: [for (final strip in config.freeStrips) rng.nextInt(strip.length)],
          betPerLine: betPerLine,
          lines: lines,
          expandingSymbol: expanding,
        );
        free.add(s);
        uncapped += s.total;
        remaining += s.freeSpinsAwarded;
      }
    }

    // Funciones de bar: avances tras una jugada sin premio, o retener para la próxima.
    var nudges = 0;
    var holdOffer = false;
    final hn = config.holdNudge;
    if (hn != null) {
      if (uncapped == 0 && rng.nextInt(1000) < hn.nudgeChancePer1000) {
        nudges = pickWeighted(hn.nudges, rng);
      } else if (held == null && rng.nextInt(1000) < hn.holdChancePer1000) {
        holdOffer = true;
      }
    }

    return RoundResult(
      machineId: config.id,
      configVersion: config.version,
      betPerLine: betPerLine,
      lines: lines,
      base: base,
      freeSpins: free,
      wheel: wheel,
      holdWin: hold,
      expandingSymbol: expanding,
      nudgesAwarded: nudges,
      holdOffered: holdOffer,
      held: held ?? List.filled(config.reels, false),
      uncappedWin: uncapped,
      totalWin: uncapped > cap ? cap : uncapped,
    );
  }

  /// Aplica avances: [plan][r] = cuántas posiciones baja el rodillo r
  /// (el símbolo de arriba entra en la ventana). La suma no puede superar
  /// los avances otorgados.
  RoundResult applyNudges(RoundResult round, List<int> plan) {
    if (plan.length != config.reels || plan.any((n) => n < 0) || plan.fold(0, (a, n) => a + n) > round.nudgesAwarded) {
      throw ArgumentError('plan de avances inválido');
    }
    final stops = [
      for (var r = 0; r < config.reels; r++) (round.base.stops[r] - plan[r]) % config.baseStrips[r].length,
    ];
    final base = evaluate(mode: SpinMode.base, stops: stops, betPerLine: round.betPerLine, lines: round.lines);
    final cap = round.totalBet * config.maxWinMultiplier;
    return round.copyWith(base: base, uncappedWin: base.total, totalWin: base.total > cap ? cap : base.total);
  }

  SpinOutcome _withCoins(SpinOutcome s, SlotRng rng) {
    final hw = config.holdWin!;
    final coins = <CoinCell>[];
    for (var r = 0; r < config.reels; r++) {
      for (var row = 0; row < config.rows; row++) {
        if (s.grid[r][row] == hw.coinSymbol) coins.add(_coin(r, row, rng));
      }
    }
    return SpinOutcome(
      mode: s.mode,
      stops: s.stops,
      grid: s.grid,
      lineWins: s.lineWins,
      scatterCount: s.scatterCount,
      scatterWin: s.scatterWin,
      bonusCount: s.bonusCount,
      freeSpinsAwarded: s.freeSpinsAwarded,
      bonusTriggered: s.bonusTriggered,
      expansion: s.expansion,
      coins: coins,
    );
  }

  CoinCell _coin(int reel, int row, SlotRng rng) {
    final hw = config.holdWin!;
    var r = rng.nextInt(hw.totalWeight);
    for (final v in hw.values) {
      if (r < v.weight) return CoinCell(reel: reel, row: row, multiplier: v.multiplier, label: v.label);
      r -= v.weight;
    }
    throw StateError('tabla de monedas vacía');
  }

  /// Bonus de monedas: las monedas quedan fijas; cada re-giro puede llenar
  /// casillas libres y, si cae al menos una, los re-giros vuelven al máximo.
  HoldWinResult _playHoldWin(List<CoinCell> initial, int totalBet, SlotRng rng) {
    final hw = config.holdWin!;
    final cells = config.reels * config.rows;
    final filled = {for (final c in initial) c.reel * config.rows + c.row};
    final steps = <HoldStep>[];
    var left = hw.respins;
    while (left > 0 && filled.length < cells) {
      left--;
      final fresh = <CoinCell>[];
      for (var r = 0; r < config.reels; r++) {
        for (var row = 0; row < config.rows; row++) {
          final key = r * config.rows + row;
          if (filled.contains(key)) continue;
          if (rng.nextInt(10000) < hw.landChancePer10000) {
            fresh.add(_coin(r, row, rng));
            filled.add(key);
          }
        }
      }
      if (fresh.isNotEmpty) left = hw.respins;
      steps.add(HoldStep(newCoins: fresh, respinsLeft: filled.length == cells ? 0 : left));
    }
    final grand = filled.length == cells;
    final sum = [...initial, for (final s in steps) ...s.newCoins].fold(0, (a, c) => a + c.multiplier);
    return HoldWinResult(
      initial: initial,
      steps: steps,
      grand: grand,
      amount: (sum + (grand ? hw.grandMultiplier : 0)) * totalBet,
    );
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
    String? expandingSymbol,
  }) {
    final strips = mode == SpinMode.base ? config.baseStrips : config.freeStrips;
    final grid = [
      for (var r = 0; r < config.reels; r++)
        [for (var row = 0; row < config.rows; row++) strips[r][(stops[r] + row) % strips[r].length]],
    ];
    final fs = config.freeSpins;
    final modeMult = mode == SpinMode.free ? (fs?.multiplier ?? 1) : 1;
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
    final awards = mode == SpinMode.free ? (fs?.retrigger ?? fs?.awards) : fs?.awards;
    final awarded = awards?[scatters] ?? 0;

    ExpansionWin? expansion;
    if (expandingSymbol != null) {
      final reels = [
        for (var r = 0; r < config.reels; r++)
          if (grid[r].contains(expandingSymbol)) r,
      ];
      final pay = config.pays[expandingSymbol]?[reels.length] ?? 0;
      if (pay > 0) {
        final perLine = pay * betPerLine * modeMult;
        expansion = ExpansionWin(symbolId: expandingSymbol, reels: reels, perLine: perLine, amount: perLine * lines);
      }
    }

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
      expansion: expansion,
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
