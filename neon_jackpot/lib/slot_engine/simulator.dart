import 'dart:math';

import 'model/slot_config.dart';
import 'model/spin_result.dart';
import 'rng.dart';
import 'seeded_rng.dart';
import 'spin_engine.dart';

/// Simulación de Monte Carlo para verificar RTP, frecuencia de aciertos,
/// distribución de premios y frecuencia de bonus de una configuración.
class SimulationReport {
  SimulationReport(this.config, this.rounds, this.lines, {this.note});

  final SlotConfig config;
  final int rounds;
  final int lines;
  final String? note;

  int totalBet = 0;
  int totalWin = 0;
  int baseWin = 0;
  int freeSpinsWin = 0;
  int bonusWin = 0;
  int hits = 0;
  int freeSpinTriggers = 0;
  int freeSpinsPlayed = 0;
  int bonusTriggers = 0;
  int cappedRounds = 0;
  int nudgeOffers = 0;
  int holdOffers = 0;
  double maxMultiplier = 0;
  final tiers = {for (final t in WinTier.values) t: 0};
  double _sumSq = 0;

  double get rtp => totalWin / totalBet;
  double get hitFrequency => hits / rounds;
  double get rtpMargin95 {
    final mean = rtp;
    return 1.96 * sqrt((_sumSq / rounds - mean * mean) / rounds);
  }

  void add(GameRound r) {
    totalBet += r.totalBet;
    totalWin += r.totalWin;
    baseWin += r.baseWin;
    freeSpinsWin += r.freeWin;
    bonusWin += r.bonusWin;
    if (r.totalWin > 0) hits++;
    if (r.freeTriggered) freeSpinTriggers++;
    freeSpinsPlayed += r.freePlayed;
    if (r.bonusTriggered) bonusTriggers++;
    if (r.capped) cappedRounds++;
    if (r is RoundResult) {
      if (r.nudgesAwarded > 0) nudgeOffers++;
      if (r.holdOffered) holdOffers++;
    }
    final m = r.multiplier;
    if (m > maxMultiplier) maxMultiplier = m;
    tiers[r.tier] = tiers[r.tier]! + 1;
    _sumSq += m * m;
  }

  String format() {
    String pct(num v) => '${(v * 100).toStringAsFixed(2)} %';
    String share(int part) => pct(part / totalBet);
    String every(int n) => n == 0 ? 'nunca' : '1 cada ${(rounds / n).toStringAsFixed(1)} rondas';
    final bonusName = config.holdWin != null ? 'bonus monedas ' : 'rueda bonus ..';
    final b = StringBuffer()
      ..writeln(
        '=== ${config.name} (v${config.version}) — $rounds rondas, ${config.isWays ? 'formas' : '$lines líneas'} ===',
      )
      ..writeln('RTP total ............ ${pct(rtp)}  (±${pct(rtpMargin95)} IC95)')
      ..writeln('  juego base ......... ${share(baseWin)}')
      ..writeln('  giros gratis ....... ${share(freeSpinsWin)}')
      ..writeln('  $bonusName...... ${share(bonusWin)}')
      ..writeln('  (ajuste por tope) .. ${share(totalWin - baseWin - freeSpinsWin - bonusWin)}')
      ..writeln('Frecuencia de acierto  ${pct(hitFrequency)}')
      ..writeln(
        'Giros gratis ......... ${every(freeSpinTriggers)} '
        '(promedio ${(freeSpinTriggers == 0 ? 0 : freeSpinsPlayed / freeSpinTriggers).toStringAsFixed(1)} giros)',
      )
      ..writeln(
        '${config.holdWin != null ? 'Bonus monedas ........' : 'Rueda bonus ..........'} ${every(bonusTriggers)}',
      );
    if (config.holdNudge != null) {
      b
        ..writeln('Avances ofrecidos .... ${every(nudgeOffers)}')
        ..writeln('Retener ofrecido ..... ${every(holdOffers)}');
    }
    b
      ..writeln(
        'Premio máximo visto .. x${maxMultiplier.toStringAsFixed(1)}  (rondas con tope x${config.maxWinMultiplier}: $cappedRounds)',
      )
      ..writeln('Distribución de premios (sobre apuesta total):');
    const labels = {
      WinTier.none: 'sin premio      ',
      WinTier.partial: '< x1            ',
      WinTier.even: 'x1 – x2         ',
      WinTier.small: 'x2 – x10        ',
      WinTier.medium: 'x10 – x100      ',
      WinTier.large: 'x100 – x500     ',
      WinTier.extraordinary: 'x500 – x1000    ',
    };
    for (final t in WinTier.values) {
      final n = tiers[t]!;
      b.writeln('  ${labels[t]} ${pct(n / rounds).padLeft(9)}   ${every(n)}');
    }
    if (note != null) b.writeln(note);
    return b.toString();
  }
}

class Simulator {
  static SimulationReport run(SlotConfig config, {required int rounds, int? lines, int seed = 1}) {
    final l = lines ?? config.defaultLines;
    final rng = SeededSlotRng(seed);
    final bet = config.betPerLineLevels.first;
    if (config.holdNudge != null) return _runClassic(config, rounds, l, bet, rng);
    final engine = GameEngine.of(config);
    final report = SimulationReport(config, rounds, l);
    for (var i = 0; i < rounds; i++) {
      report.add(engine.play(bet: bet, lines: l, rng: rng));
    }
    return report;
  }

  /// Máquina de bar: el RTP depende de cómo juega la persona. Se simula con
  /// avances óptimos (se prueban todas las combinaciones) y con la retención
  /// recomendada (se retiene el par de rodillos con mayor valor esperado,
  /// calculado exactamente recorriendo el rodillo libre).
  static SimulationReport _runClassic(SlotConfig config, int rounds, int lines, int bet, SlotRng rng) {
    final engine = SpinEngine(config);
    final report = SimulationReport(
      config,
      rounds,
      lines,
      note: 'Estrategia: avances óptimos y retención recomendada (par de mayor valor esperado).',
    );
    final baseEv = expectedBaseWin(engine, bet, lines);
    RoundResult? prev;
    for (var i = 0; i < rounds; i++) {
      List<bool>? held;
      if (prev != null && prev.holdOffered) held = bestHold(engine, prev, baseEv);
      var r = engine.playRound(
        betPerLine: bet,
        lines: lines,
        rng: rng,
        held: held,
        heldStops: held == null ? null : prev!.base.stops,
      );
      if (r.nudgesAwarded > 0) r = engine.applyNudges(r, bestNudges(engine, r));
      report.add(r);
      prev = r;
    }
    return report;
  }

  /// Valor esperado exacto de una jugada base sin retener.
  static double expectedBaseWin(SpinEngine e, int bet, int lines) {
    final s = e.config.baseStrips;
    var sum = 0, n = 0;
    void rec(int r, List<int> stops) {
      if (r == s.length) {
        sum += e.evaluate(mode: SpinMode.base, stops: stops, betPerLine: bet, lines: lines).total;
        n++;
        return;
      }
      for (var i = 0; i < s[r].length; i++) {
        rec(r + 1, [...stops, i]);
      }
    }

    rec(0, []);
    return sum / n;
  }

  /// Retención recomendada: el par de rodillos cuyo valor esperado (girando
  /// el tercero) supera al de una jugada normal; si ninguno, no retiene.
  static List<bool>? bestHold(SpinEngine e, RoundResult prev, double baseEv) {
    final n = e.config.reels;
    List<bool>? best;
    var bestEv = baseEv;
    for (var free = 0; free < n; free++) {
      final strip = e.config.baseStrips[free];
      var sum = 0;
      for (var i = 0; i < strip.length; i++) {
        final stops = [...prev.base.stops];
        stops[free] = i;
        sum += e.evaluate(mode: SpinMode.base, stops: stops, betPerLine: prev.betPerLine, lines: prev.lines).total;
      }
      final ev = sum / strip.length;
      if (ev > bestEv) {
        bestEv = ev;
        best = [for (var r = 0; r < n; r++) r != free];
      }
    }
    return best;
  }

  /// Avances óptimos: prueba todas las formas de repartirlos.
  static List<int> bestNudges(SpinEngine e, RoundResult r) {
    final n = e.config.reels;
    var best = List.filled(n, 0);
    var bestWin = 0;
    void rec(int reel, int left, List<int> plan) {
      if (reel == n) {
        final w = e.applyNudges(r, plan).totalWin;
        if (w > bestWin) {
          bestWin = w;
          best = [...plan];
        }
        return;
      }
      for (var k = 0; k <= left; k++) {
        rec(reel + 1, left - k, [...plan, k]);
      }
    }

    rec(0, r.nudgesAwarded, []);
    return best;
  }
}
