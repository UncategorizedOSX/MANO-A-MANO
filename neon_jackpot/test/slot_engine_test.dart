import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neon_jackpot/slot_engine/slot_engine.dart';

SlotConfig loadNeonSeven() => SlotConfig.fromJson(
  jsonDecode(File('assets/machines/neon_seven/math.json').readAsStringSync()) as Map<String, dynamic>,
);

/// Busca una parada del rodillo cuya ventana tenga [id] en la fila [row].
int stopWith(List<String> strip, String id, int row) {
  for (var i = 0; i < strip.length; i++) {
    if (strip[(i + row) % strip.length] == id) return i;
  }
  throw StateError('$id no está en la tira');
}

void main() {
  final config = loadNeonSeven();
  final engine = SpinEngine(config);

  test('StripBuilder es determinista y respeta las cantidades', () {
    final counts = {'lemon': 5, 'seven': 2, 'scatter': 1};
    final order = ['seven', 'lemon', 'scatter'];
    final a = StripBuilder.build(counts, order);
    expect(a, StripBuilder.build(counts, order));
    expect(a.length, 8);
    expect(a.where((s) => s == 'lemon').length, 5);
  });

  test('cinco sietes en la línea central pagan según la tabla', () {
    final stops = [for (final s in config.baseStrips) stopWith(s, 'seven', 1)];
    final out = engine.evaluate(mode: SpinMode.base, stops: stops, betPerLine: 1000, lines: 1);
    expect(out.lineWins.single.count, 5);
    expect(out.lineWins.single.amount, config.pays['seven']![5]! * 1000);
  });

  test('el comodín sustituye y multiplica la línea', () {
    final strips = config.baseStrips;
    final stops = [
      stopWith(strips[0], 'cherry', 1),
      stopWith(strips[1], 'wild', 1),
      stopWith(strips[2], 'cherry', 1),
      for (var r = 3; r < 5; r++) stopWith(strips[r], 'scatter', 1), // corta la racha
    ];
    final out = engine.evaluate(mode: SpinMode.base, stops: stops, betPerLine: 100, lines: 1);
    final win = out.lineWins.single;
    expect(win.symbolId, 'cherry');
    expect(win.count, 3);
    final m = config.symbol('wild').multiplier;
    expect(win.multiplier, m);
    expect(win.amount, config.pays['cherry']![3]! * m * 100);
  });

  test('giros gratis aplican su multiplicador', () {
    final stops = [for (final s in config.freeStrips) stopWith(s, 'seven', 1)];
    final out = engine.evaluate(mode: SpinMode.free, stops: stops, betPerLine: 10, lines: 1);
    expect(out.lineWins.single.amount, config.pays['seven']![5]! * 10 * config.freeSpins!.multiplier);
  });

  test('rechaza apuestas fuera de los niveles configurados', () {
    expect(() => engine.playRound(betPerLine: 1234, lines: 20, rng: SeededSlotRng(1)), throwsArgumentError);
    expect(() => engine.playRound(betPerLine: 500, lines: 21, rng: SeededSlotRng(1)), throwsArgumentError);
  });

  test('ninguna ronda supera el tope x1000 y la misma semilla repite resultados', () {
    final a = SeededSlotRng(7), b = SeededSlotRng(7);
    for (var i = 0; i < 20000; i++) {
      final r1 = engine.playRound(betPerLine: 500, lines: 20, rng: a);
      final r2 = engine.playRound(betPerLine: 500, lines: 20, rng: b);
      expect(r1.totalWin, r2.totalWin);
      expect(r1.totalWin, lessThanOrEqualTo(r1.totalBet * config.maxWinMultiplier));
    }
  });

  test('simulación: RTP y frecuencias dentro del rango de diseño', () {
    final report = Simulator.run(config, rounds: 300000, seed: 99);
    expect(report.rtp, inInclusiveRange(1.00, 1.20));
    expect(report.hitFrequency, greaterThan(0.50));
    expect(report.rounds / report.freeSpinTriggers, lessThan(90));
    expect(report.rounds / report.wheelTriggers, lessThan(110));
  });

  group('TRIPLE NOVA (clásica de 3 rodillos)', () {
    final nova = SlotConfig.fromJson(
      jsonDecode(File('assets/machines/triple_nova/math.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final e = SpinEngine(nova);

    test('dos comodines distintos se multiplican entre sí (x2 · x5 = x10)', () {
      final st = nova.baseStrips;
      final stops = [stopWith(st[0], 'bar3', 1), stopWith(st[1], 'nova5', 1), stopWith(st[2], 'nova2', 1)];
      final win = e.evaluate(mode: SpinMode.base, stops: stops, betPerLine: 10, lines: 1).lineWins.single;
      expect(win.symbolId, 'bar3');
      expect(win.multiplier, 10);
      expect(win.amount, nova.pays['bar3']![3]! * 10 * 10);
    });

    test('BAR mezclados pagan como "Cualquier BAR"', () {
      final st = nova.baseStrips;
      final stops = [stopWith(st[0], 'bar1', 1), stopWith(st[1], 'bar2', 1), stopWith(st[2], 'bar3', 1)];
      final win = e.evaluate(mode: SpinMode.base, stops: stops, betPerLine: 10, lines: 1).lineWins.single;
      expect(win.symbolId, 'Cualquier BAR');
      expect(win.amount, 2 * 10);
    });

    test('simulación dentro del rango de diseño', () {
      final r = Simulator.run(nova, rounds: 300000, seed: 3);
      expect(r.rtp, inInclusiveRange(1.00, 1.20));
      expect(r.rounds / r.wheelTriggers, lessThan(90));
    });
  });
}
