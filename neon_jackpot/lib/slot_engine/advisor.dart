import 'model/slot_config.dart';
import 'model/spin_result.dart';
import 'spin_engine.dart';

/// Asesor exacto para las funciones de bar (avances y retener).
///
/// No decide resultados: sólo calcula, sobre una ronda ya resuelta, la mejor
/// opción para el jugador. Es determinista (mismo input → misma sugerencia) y
/// es la misma estrategia con la que se publica el RTP de la máquina.
class Advisor {
  Advisor(this.engine);

  final SpinEngine engine;
  final _baseEv = <String, double>{};

  SlotConfig get config => engine.config;

  /// Valor esperado exacto de una jugada sin retener (se cachea por apuesta).
  double expectedBaseWin(int betPerLine, int lines) => _baseEv.putIfAbsent('$betPerLine/$lines', () {
    final s = config.baseStrips;
    var sum = 0, n = 0;
    void rec(int r, List<int> stops) {
      if (r == s.length) {
        sum += engine.evaluate(mode: SpinMode.base, stops: stops, betPerLine: betPerLine, lines: lines).total;
        n++;
        return;
      }
      for (var i = 0; i < s[r].length; i++) {
        rec(r + 1, [...stops, i]);
      }
    }

    rec(0, []);
    return sum / n;
  });

  /// Mejor reparto de avances: prueba todas las combinaciones posibles.
  NudgeAdvice bestNudges(RoundResult r) {
    final n = config.reels;
    var best = List.filled(n, 0);
    var bestWin = 0;
    void rec(int reel, int left, List<int> plan) {
      if (reel == n) {
        final w = engine.applyNudges(r, plan).totalWin;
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
    return NudgeAdvice(plan: best, win: bestWin);
  }

  /// Retención recomendada: el par de rodillos cuyo valor esperado (girando el
  /// otro) supera al de una jugada normal. Si ninguno conviene, no retener.
  HoldAdvice bestHold(RoundResult prev) {
    final baseEv = expectedBaseWin(prev.betPerLine, prev.lines);
    final n = config.reels;
    List<bool>? best;
    var bestEv = baseEv;
    for (var free = 0; free < n; free++) {
      final strip = config.baseStrips[free];
      var sum = 0;
      for (var i = 0; i < strip.length; i++) {
        final stops = [...prev.base.stops];
        stops[free] = i;
        sum += engine.evaluate(mode: SpinMode.base, stops: stops, betPerLine: prev.betPerLine, lines: prev.lines).total;
      }
      final ev = sum / strip.length;
      if (ev > bestEv) {
        bestEv = ev;
        best = [for (var r = 0; r < n; r++) r != free];
      }
    }
    return HoldAdvice(held: best, expected: bestEv, baseline: baseEv);
  }
}

class NudgeAdvice {
  const NudgeAdvice({required this.plan, required this.win});
  final List<int> plan;
  final int win;
  Map<String, Object?> toJson() => {'plan': plan, 'win': win};
}

class HoldAdvice {
  const HoldAdvice({required this.held, required this.expected, required this.baseline});

  /// null = no conviene retener.
  final List<bool>? held;
  final double expected;
  final double baseline;
  Map<String, Object?> toJson() => {'held': held, 'expected': expected, 'baseline': baseline};
}
