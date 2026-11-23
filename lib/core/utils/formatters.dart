import 'package:intl/intl.dart';

/// Moneda: pesos argentinos con el formato habitual en el país: "$ 12.500"
/// (el patrón es_AR de intl ubica el símbolo al final, por eso se arma a mano).
String formatMoney(num amount, String currency) {
  final decimals = amount % 1 == 0 ? 0 : 2;
  final number = NumberFormat.decimalPatternDigits(locale: 'es_AR', decimalDigits: decimals)
      .format(amount);
  final symbol = currency == 'ARS' ? r'$' : currency;
  return '$symbol $number';
}

String formatCount(int n) => NumberFormat.compact(locale: 'es').format(n);

/// Fecha argentina: 23/11/2026
String formatDate(DateTime d) => DateFormat('dd/MM/yyyy', 'es_AR').format(d.toLocal());

/// Fecha y hora argentina: 23/11/2026 18:05
String formatDateTime(DateTime d) => DateFormat('dd/MM/yyyy HH:mm', 'es_AR').format(d.toLocal());
