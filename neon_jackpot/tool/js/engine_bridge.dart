// Puente del motor Dart a JavaScript (dart compile js). El prototipo HTML usa
// exactamente el mismo código que la app y que usará el servidor.
//
//   dart compile js -O2 -o docs/prototype/src/engine.js tool/js/engine_bridge.dart
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:neon_jackpot/slot_engine/advisor.dart';
import 'package:neon_jackpot/slot_engine/model/slot_config.dart';
import 'package:neon_jackpot/slot_engine/model/spin_result.dart';
import 'package:neon_jackpot/slot_engine/rng.dart';
import 'package:neon_jackpot/slot_engine/spin_engine.dart';

final _engines = <String, GameEngine>{};
final _advisors = <String, Advisor>{};
final _last = <String, RoundResult>{};
final _rng = SecureSlotRng();

String _info(SlotConfig c) => jsonEncode({
  'id': c.id,
  'type': c.type,
  'reels': c.reels,
  'rows': c.rows,
  'symbols': [
    for (final s in c.symbols) {'id': s.id, 'name': s.name, 'kind': s.kind.name, 'multiplier': s.multiplier},
  ],
  'base': c.baseStrips,
  'free': c.freeStrips,
});

String _play(String id, int bet, int lines, String? heldJson) {
  final e = _engines[id]!;
  if (e is SpinEngine) {
    List<bool>? held;
    final prev = _last[id];
    if (heldJson != null) {
      // Igual que hará el servidor: sólo se puede retener si la jugada anterior lo ofreció.
      if (prev == null || !prev.holdOffered) throw StateError('RETENER no está disponible');
      held = (jsonDecode(heldJson) as List).cast<bool>();
    }
    final r = e.playRound(
      betPerLine: bet,
      lines: lines,
      rng: _rng,
      held: held,
      heldStops: held == null ? null : prev!.base.stops,
    );
    _last[id] = r;
    return jsonEncode(r.toJson());
  }
  return jsonEncode(e.play(bet: bet, lines: lines, rng: _rng).toJson());
}

String _nudge(String id, String planJson) {
  final e = _engines[id]! as SpinEngine;
  final prev = _last[id];
  if (prev == null || prev.nudgesAwarded == 0) throw StateError('no hay avances disponibles');
  final r = e.applyNudges(prev, (jsonDecode(planJson) as List).cast<int>());
  _last.remove(id); // los avances se consumen una sola vez
  return jsonEncode(r.toJson());
}

Advisor _advisor(String id) => _advisors.putIfAbsent(id, () => Advisor(_engines[id]! as SpinEngine));

/// Sugerencias del asesor sobre la última ronda (no cambian ningún resultado).
String _adviseNudge(String id) {
  final r = _last[id];
  if (r == null || r.nudgesAwarded == 0) return 'null';
  return jsonEncode(_advisor(id).bestNudges(r).toJson());
}

String _adviseHold(String id) {
  final r = _last[id];
  if (r == null || !r.holdOffered) return 'null';
  return jsonEncode(_advisor(id).bestHold(r).toJson());
}

void main() {
  final api = JSObject();
  api['load'] = ((JSString json) {
    final c = SlotConfig.fromJson(jsonDecode(json.toDart) as Map<String, dynamic>);
    _engines[c.id] = GameEngine.of(c);
    return _info(c).toJS;
  }).toJS;
  api['play'] = ((JSString id, JSNumber bet, JSNumber lines, JSString? held) => _play(
    id.toDart,
    bet.toDartInt,
    lines.toDartInt,
    held?.toDart,
  ).toJS).toJS;
  api['nudge'] = ((JSString id, JSString plan) => _nudge(id.toDart, plan.toDart).toJS).toJS;
  api['adviseNudge'] = ((JSString id) => _adviseNudge(id.toDart).toJS).toJS;
  api['adviseHold'] = ((JSString id) => _adviseHold(id.toDart).toJS).toJS;
  globalContext['NJEngine'] = api;
}
