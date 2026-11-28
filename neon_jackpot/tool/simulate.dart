// Simulación estadística de una máquina.
//   dart run tool/simulate.dart neon_seven 1000000 [líneas] [semilla]        → reporte legible
//   dart run tool/simulate.dart neon_seven 2000000 --json --runs 10           → JSONL (una corrida por línea)
import 'dart:convert';
import 'dart:io';

import 'package:neon_jackpot/slot_engine/slot_engine.dart';

void main(List<String> args) {
  final json = args.contains('--json');
  final runsIdx = args.indexOf('--runs');
  final runs = runsIdx >= 0 ? int.parse(args[runsIdx + 1]) : 1;
  final pos = [
    for (var i = 0; i < args.length; i++)
      if (!args[i].startsWith('--') && (i == 0 || args[i - 1] != '--runs')) args[i],
  ];
  final id = pos.isNotEmpty ? pos[0] : 'neon_seven';
  final rounds = pos.length > 1 ? int.parse(pos[1]) : 1000000;
  final config = SlotConfig.fromJson(
    jsonDecode(File('assets/machines/$id/math.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final lines = pos.length > 2 ? int.parse(pos[2]) : null;
  final seed0 = pos.length > 3 ? int.parse(pos[3]) : 20261127;
  for (var run = 0; run < runs; run++) {
    final seed = seed0 + run * 7919;
    final sw = Stopwatch()..start();
    final r = Simulator.run(config, rounds: rounds, lines: lines, seed: seed);
    if (json) {
      stdout.writeln(
        jsonEncode({
          'machine': id,
          'version': config.version,
          'seed': seed,
          'rounds': rounds,
          'total_bet': r.totalBet,
          'total_win': r.totalWin,
          'rtp': r.rtp,
          'hit_rate': r.hitFrequency,
          'free_triggers': r.freeSpinTriggers,
          'bonus_triggers': r.bonusTriggers,
          'max_x': r.maxMultiplier,
          'capped_rounds': r.cappedRounds,
          'ms': sw.elapsedMilliseconds,
        }),
      );
    } else {
      stdout.write(r.format());
      stdout.writeln('(${sw.elapsed.inMilliseconds} ms, semilla $seed)');
    }
  }
}
