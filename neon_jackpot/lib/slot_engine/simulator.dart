import 'dart:math';

import 'model/slot_config.dart';
import 'model/spin_result.dart';
import 'rng.dart';
import 'spin_engine.dart';

/// Simulación de Monte Carlo para verificar RTP, frecuencia de aciertos,
/// distribución de premios y frecuencia de bonus de una configuración.
class SimulationReport {
  SimulationReport(this.config, this.rounds, this.lines);

  final SlotConfig config;
  final int rounds;
  final int lines;

  int totalBet = 0;
  int totalWin = 0;
  int baseLineWin = 0;
  int baseScatterWin = 0;
  int freeSpinsWin = 0;
  int wheelWin = 0;
  int hits = 0;
  int freeSpinTriggers = 0;
  int freeSpinsPlayed = 0;
  int wheelTriggers = 0;
  int cappedRounds = 0;
  double maxMultiplier = 0;
  final tiers = {for (final t in WinTier.values) t: 0};
  double _sumSq = 0; // suma de (premio/apuesta)^2 para el intervalo de confianza

  double get rtp => totalWin / totalBet;
  double get hitFrequency => hits / rounds;

  /// Error estándar del RTP y margen al 95 %.
  double get rtpMargin95 {
    final mean = rtp;
    final variance = _sumSq / rounds - mean * mean;
    return 1.96 * sqrt(variance / rounds);
  }

  void add(RoundResult r) {
    final bet = r.totalBet;
    totalBet += bet;
    totalWin += r.totalWin;
    baseLineWin += r.base.lineTotal;
    baseScatterWin += r.base.scatterWin;
    freeSpinsWin += r.freeSpins.fold(0, (a, s) => a + s.total);
    wheelWin += r.wheel?.amount ?? 0;
    if (r.totalWin > 0) hits++;
    if (r.base.freeSpinsAwarded > 0) freeSpinTriggers++;
    freeSpinsPlayed += r.freeSpins.length;
    if (r.wheel != null) wheelTriggers++;
    if (r.capped) cappedRounds++;
    final m = r.multiplier;
    if (m > maxMultiplier) maxMultiplier = m;
    tiers[r.tier] = tiers[r.tier]! + 1;
    _sumSq += m * m;
  }

  String format() {
    String pct(num v) => '${(v * 100).toStringAsFixed(2)} %';
    String share(int part) => pct(part / totalBet);
    String every(int n) => n == 0 ? 'nunca' : '1 cada ${(rounds / n).toStringAsFixed(1)} rondas';
    final b = StringBuffer()
      ..writeln('=== ${config.name} (v${config.version}) — $rounds rondas, $lines líneas ===')
      ..writeln('RTP total ............ ${pct(rtp)}  (±${pct(rtpMargin95)} IC95)')
      ..writeln('  líneas base ........ ${share(baseLineWin)}')
      ..writeln('  scatter base ....... ${share(baseScatterWin)}')
      ..writeln('  giros gratis ....... ${share(freeSpinsWin)}')
      ..writeln('  rueda bonus ........ ${share(wheelWin)}')
      ..writeln('  (ajuste por tope) .. ${share(totalWin - baseLineWin - baseScatterWin - freeSpinsWin - wheelWin)}')
      ..writeln('Frecuencia de acierto  ${pct(hitFrequency)}')
      ..writeln(
        'Giros gratis ......... ${every(freeSpinTriggers)} '
        '(promedio ${(freeSpinTriggers == 0 ? 0 : freeSpinsPlayed / freeSpinTriggers).toStringAsFixed(1)} giros)',
      )
      ..writeln('Rueda bonus .......... ${every(wheelTriggers)}')
      ..writeln(
        'Premio máximo visto .. x${maxMultiplier.toStringAsFixed(1)}  '
        '(rondas con tope x${config.maxWinMultiplier}: $cappedRounds)',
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
    return b.toString();
  }
}

class Simulator {
  static SimulationReport run(SlotConfig config, {required int rounds, int? lines, int seed = 1}) {
    final l = lines ?? config.defaultLines;
    final engine = SpinEngine(config);
    final rng = SeededSlotRng(seed);
    final report = SimulationReport(config, rounds, l);
    final bet = config.betPerLineLevels.first;
    for (var i = 0; i < rounds; i++) {
      report.add(engine.playRound(betPerLine: bet, lines: l, rng: rng));
    }
    return report;
  }
}
