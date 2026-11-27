/// Configuración de mecánicas opcionales. Cada máquina activa sólo las que
/// declara en su math.json.
library;

int _i(Object? v) => v as int;
Map<int, int> intMap(Object? json) =>
    (json as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(int.parse(k), v as int));

class Weighted<T> {
  const Weighted(this.value, this.weight);
  final T value;
  final int weight;
}

/// Símbolo expansivo de los giros gratis (estilo "libro"): al empezar los
/// giros se elige uno; si aparece en suficientes rodillos, los cubre enteros y
/// paga en todas las líneas jugadas aunque los rodillos no sean consecutivos.
class ExpandingConfig {
  const ExpandingConfig(this.candidates);
  final List<Weighted<String>> candidates;

  factory ExpandingConfig.fromJson(List<dynamic> json) => ExpandingConfig([
    for (final e in json.cast<Map<String, dynamic>>()) Weighted(e['id'] as String, _i(e['weight'])),
  ]);
}

class CoinValue {
  const CoinValue({required this.multiplier, required this.weight, this.label});

  /// Valor de la moneda en múltiplos de la apuesta total.
  final int multiplier;
  final int weight;

  /// "MINI", "MINOR", "MAJOR" para las monedas jackpot.
  final String? label;
}

/// Monedas que se fijan y re-giran ("Hold & Win").
class HoldWinConfig {
  const HoldWinConfig({
    required this.coinSymbol,
    required this.triggerCount,
    required this.respins,
    required this.landChancePer10000,
    required this.values,
    required this.grandMultiplier,
  });

  final String coinSymbol;

  /// Monedas visibles necesarias para activar el bonus (6).
  final int triggerCount;

  /// Re-giros otorgados; se reinician con cada moneda nueva (3).
  final int respins;

  /// Probabilidad de que caiga una moneda en cada casilla libre, por re-giro.
  final int landChancePer10000;
  final List<CoinValue> values;

  /// Premio GRAND por llenar la pantalla, en múltiplos de la apuesta total.
  final int grandMultiplier;

  int get totalWeight => values.fold(0, (a, v) => a + v.weight);

  factory HoldWinConfig.fromJson(Map<String, dynamic> json) => HoldWinConfig(
    coinSymbol: json['coinSymbol'] as String,
    triggerCount: _i(json['triggerCount']),
    respins: _i(json['respins']),
    landChancePer10000: _i(json['landChancePer10000']),
    values: [
      for (final v in (json['values'] as List).cast<Map<String, dynamic>>())
        CoinValue(multiplier: _i(v['multiplier']), weight: _i(v['weight']), label: v['label'] as String?),
    ],
    grandMultiplier: _i(json['grandMultiplier']),
  );
}

/// Funciones de máquina de bar: RETENER (el jugador elige rodillos que no giran
/// en la próxima jugada) y AVANCES (bajar rodillos una posición tras una jugada
/// sin premio). Ambas se otorgan al azar y se informan en el resultado.
class HoldNudgeConfig {
  const HoldNudgeConfig({required this.holdChancePer1000, required this.nudgeChancePer1000, required this.nudges});

  final int holdChancePer1000;
  final int nudgeChancePer1000;
  final List<Weighted<int>> nudges;

  int get nudgeWeight => nudges.fold(0, (a, n) => a + n.weight);

  factory HoldNudgeConfig.fromJson(Map<String, dynamic> json) => HoldNudgeConfig(
    holdChancePer1000: _i(json['holdChancePer1000']),
    nudgeChancePer1000: _i(json['nudgeChancePer1000']),
    nudges: [
      for (final n in (json['nudges'] as List).cast<Map<String, dynamic>>()) Weighted(_i(n['count']), _i(n['weight'])),
    ],
  );
}

/// Rodillos dinámicos con pagos por adyacencia ("formas") y cascadas.
class WaysConfig {
  const WaysConfig({
    required this.minRows,
    required this.maxRows,
    required this.heightWeights,
    required this.betMultiplier,
    required this.freeTumbleStep,
  });

  final int minRows;
  final int maxRows;

  /// Peso de cada altura posible (minRows..maxRows).
  final List<int> heightWeights;

  /// Apuesta total = ficha × betMultiplier. Los pagos están en fichas.
  final int betMultiplier;

  /// En giros gratis, el multiplicador sube esto por cada cascada ganadora
  /// dentro del mismo giro.
  final int freeTumbleStep;

  factory WaysConfig.fromJson(Map<String, dynamic> json) => WaysConfig(
    minRows: _i(json['minRows']),
    maxRows: _i(json['maxRows']),
    heightWeights: (json['heightWeights'] as List).cast<int>(),
    betMultiplier: _i(json['betMultiplier']),
    freeTumbleStep: _i(json['freeTumbleStep'] ?? 1),
  );
}
