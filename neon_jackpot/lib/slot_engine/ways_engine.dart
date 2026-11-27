import 'model/slot_config.dart';
import 'model/slot_symbol.dart';
import 'model/spin_result.dart';
import 'rng.dart';
import 'spin_engine.dart';

/// Motor de rodillos dinámicos con pagos por formas y cascadas.
///
/// - Cada rodillo muestra entre `minRows` y `maxRows` símbolos (altura al azar
///   por giro). Formas posibles = producto de las alturas (hasta 7⁶ = 117.649).
/// - Un símbolo paga si aparece en rodillos consecutivos desde la izquierda;
///   formas = producto de cuántas veces aparece (o un comodín) en cada rodillo.
/// - Cascada: los símbolos ganadores desaparecen, los de arriba caen y entran
///   los que siguen en la tira por encima. No se usa azar extra: todo sale de
///   la parada inicial, por lo que es reproducible y auditable.
/// - Giros gratis: el multiplicador sube con cada cascada ganadora del giro
///   (x1, x2, x3…) y vuelve a x1 en el giro siguiente.
class WaysEngine implements GameEngine {
  WaysEngine(this.config) : ways = config.ways!;

  @override
  final SlotConfig config;
  final WaysConfig ways;

  @override
  GameRound play({required int bet, required int lines, required SlotRng rng}) => playRound(coin: bet, rng: rng);

  WaysRound playRound({required int coin, required SlotRng rng}) {
    if (!config.betPerLineLevels.contains(coin)) throw ArgumentError.value(coin, 'coin', 'nivel no permitido');
    final totalBet = coin * ways.betMultiplier;
    final cap = totalBet * config.maxWinMultiplier;

    final base = spin(SpinMode.base, coin, 1, rng, cap);
    var uncapped = base.total;
    final free = <WaysSpin>[];
    final fs = config.freeSpins;
    if (fs != null && base.freeSpinsAwarded > 0) {
      var remaining = base.freeSpinsAwarded;
      while (remaining > 0 && free.length < fs.maxSpins && uncapped < cap) {
        remaining--;
        final s = spin(SpinMode.free, coin, 1, rng, cap - uncapped);
        free.add(s);
        uncapped += s.total;
        remaining += s.freeSpinsAwarded;
      }
    }
    return WaysRound(
      coin: coin,
      betMultiplier: ways.betMultiplier,
      base: base,
      freeSpins: free,
      uncappedWin: uncapped,
      totalWin: uncapped > cap ? cap : uncapped,
    );
  }

  WaysSpin spin(SpinMode mode, int coin, int startMult, SlotRng rng, int budget) {
    final strips = mode == SpinMode.base ? config.baseStrips : config.freeStrips;
    final heights = [for (var r = 0; r < config.reels; r++) ways.minRows + _pickHeight(rng)];
    final stops = [for (final s in strips) rng.nextInt(s.length)];
    return resolve(mode: mode, heights: heights, stops: stops, coin: coin, startMult: startMult, budget: budget);
  }

  int _pickHeight(SlotRng rng) {
    var r = rng.nextInt(ways.heightWeights.fold(0, (a, w) => a + w));
    for (final (i, w) in ways.heightWeights.indexed) {
      if (r < w) return i;
      r -= w;
    }
    throw StateError('pesos de altura vacíos');
  }

  /// Resolución determinista de un giro a partir de alturas y paradas.
  WaysSpin resolve({
    required SpinMode mode,
    required List<int> heights,
    required List<int> stops,
    required int coin,
    int startMult = 1,
    int? budget,
  }) {
    final strips = mode == SpinMode.base ? config.baseStrips : config.freeStrips;
    final tops = [...stops];
    var grid = [
      for (var r = 0; r < config.reels; r++)
        [for (var i = 0; i < heights[r]; i++) strips[r][(stops[r] + i) % strips[r].length]],
    ];
    final cascades = <Cascade>[];
    var mult = startMult;
    var won = 0;
    final step = mode == SpinMode.free ? ways.freeTumbleStep : 0;
    while (true) {
      final wins = evaluate(grid, coin, mult);
      cascades.add(
        Cascade(
          grid: [
            for (final c in grid) [...c],
          ],
          wins: wins,
          multiplier: mult,
        ),
      );
      if (wins.isEmpty) break;
      won += cascades.last.total;
      if (budget != null && won >= budget) break; // tope alcanzado: no siguen las cascadas
      final remove = {for (final w in wins) ...w.positions};
      grid = [
        for (var r = 0; r < config.reels; r++)
          () {
            final keep = [
              for (var i = 0; i < grid[r].length; i++)
                if (!remove.contains((r, i))) grid[r][i],
            ];
            final k = grid[r].length - keep.length;
            final len = strips[r].length;
            final fresh = [for (var j = k; j >= 1; j--) strips[r][(tops[r] - j) % len]];
            tops[r] = (tops[r] - k) % len;
            return [...fresh, ...keep];
          }(),
      ];
      mult += step;
    }
    // Los scatters se cuentan en la grilla inicial del giro (regla publicada en la tabla de premios).
    final first = cascades.first.grid;
    final scatters = first.fold(0, (a, c) => a + c.where((id) => config.symbol(id).isScatter).length);
    final fs = config.freeSpins;
    final awards = mode == SpinMode.free ? (fs?.retrigger ?? fs?.awards) : fs?.awards;
    var awarded = 0;
    if (awards != null && awards.isNotEmpty) {
      final top = awards.keys.reduce((a, b) => a > b ? a : b);
      awarded = awards[scatters > top ? top : scatters] ?? 0;
    }
    return WaysSpin(
      mode: mode,
      heights: heights,
      stops: stops,
      cascades: cascades,
      scatterCount: scatters,
      freeSpinsAwarded: awarded,
    );
  }

  List<WaysWin> evaluate(List<List<String>> grid, int coin, int mult) {
    final wins = <WaysWin>[];
    for (final entry in config.pays.entries) {
      final id = entry.key;
      if (config.symbol(id).kind != SymbolKind.regular) continue;
      var reels = 0, count = 1;
      final positions = <(int, int)>[];
      for (var r = 0; r < grid.length; r++) {
        var n = 0;
        for (var i = 0; i < grid[r].length; i++) {
          final s = grid[r][i];
          if (s == id || config.symbol(s).isWild) {
            n++;
            positions.add((r, i));
          }
        }
        if (n == 0) break;
        count *= n;
        reels++;
      }
      final pay = entry.value[reels] ?? 0;
      if (pay > 0) {
        final kept = positions.where((p) => p.$1 < reels).toList();
        wins.add(
          WaysWin(
            symbolId: id,
            reels: reels,
            ways: count,
            basePay: pay,
            multiplier: mult,
            amount: pay * count * coin * mult,
            positions: kept,
          ),
        );
      }
    }
    return wins;
  }
}
