import 'dart:math';

/// Fuente de aleatoriedad del motor. El resultado de una ronda depende
/// únicamente de los valores que entrega esta interfaz, lo que permite:
/// - producción: [SecureSlotRng] (o el RNG del servidor en la etapa 4);
/// - simulación/tests: [SeededSlotRng], reproducible con una semilla.
abstract interface class SlotRng {
  /// Entero uniforme en [0, max).
  int nextInt(int max);
}

class SecureSlotRng implements SlotRng {
  SecureSlotRng() : _r = Random.secure();
  final Random _r;
  @override
  int nextInt(int max) => _r.nextInt(max);
}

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
