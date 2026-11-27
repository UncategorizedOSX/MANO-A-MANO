import 'package:intl/intl.dart';

final _coins = NumberFormat.decimalPattern('es');

/// 20000000 → "20.000.000"
String formatCoins(int value) => _coins.format(value);

/// 2500000 → "2,5M", 10000 → "10K" (para botones compactos).
String formatCompact(int value) => NumberFormat.compact(locale: 'es').format(value);
