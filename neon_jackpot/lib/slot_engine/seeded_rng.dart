import 'rng.dart';

/// Sólo para simulaciones y tests en la VM de Dart (usa enteros de 64 bits,
/// por eso no se compila a JavaScript).
/// xorshift128+ reproducible y rápido para simulaciones de millones de rondas.
class SeededSlotRng implements SlotRng {
  SeededSlotRng(int seed) {
    _s0 = _mix(seed ^ 0x2545F4914F6CDD1D);
    _s1 = _mix(_s0 ^ 0x9E3779B97F4A7C15);
    if (_s0 == 0 && _s1 == 0) _s1 = 1;
  }

  late int _s0;
  late int _s1;

  static int _mix(int z) {
    z = (z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9;
    z = (z ^ (z >>> 27)) * 0x94D049BB133111EB;
    return z ^ (z >>> 31);
  }

  int _next() {
    var s1 = _s0;
    final s0 = _s1;
    _s0 = s0;
    s1 ^= s1 << 23;
    _s1 = s1 ^ s0 ^ (s1 >>> 17) ^ (s0 >>> 26);
    return _s1 + s0;
  }

  @override
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max');
    // Rechazo para evitar sesgo de módulo (usa 32 bits).
    final limit = 0x100000000 - (0x100000000 % max);
    while (true) {
      final v = _next() & 0xFFFFFFFF;
      if (v < limit) return v % max;
    }
  }
}
