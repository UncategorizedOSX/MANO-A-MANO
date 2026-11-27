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
