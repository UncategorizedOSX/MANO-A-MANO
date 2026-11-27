// Simulación estadística de una máquina.
//   dart run tool/simulate.dart neon_seven 1000000 [líneas] [semilla]
import 'dart:convert';
import 'dart:io';

import 'package:neon_jackpot/slot_engine/slot_engine.dart';

void main(List<String> args) {
  final id = args.isNotEmpty ? args[0] : 'neon_seven';
  final rounds = args.length > 1 ? int.parse(args[1]) : 1000000;
  final file = File('assets/machines/$id/math.json');
  final config = SlotConfig.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);
  final lines = args.length > 2 ? int.parse(args[2]) : null;
  final seed = args.length > 3 ? int.parse(args[3]) : 20261127;
  final sw = Stopwatch()..start();
  final report = Simulator.run(config, rounds: rounds, lines: lines, seed: seed);
  stdout.write(report.format());
  stdout.writeln('(${sw.elapsed.inMilliseconds} ms, semilla $seed)');
}
