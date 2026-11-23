import 'package:intl/intl.dart';

String formatMoney(num amount, String currency) {
  final f = NumberFormat.currency(
    locale: 'es_AR',
    symbol: currency == 'ARS' ? r'$' : '$currency ',
    decimalDigits: amount % 1 == 0 ? 0 : 2,
  );
  return f.format(amount);
}

String formatCount(int n) => NumberFormat.compact(locale: 'es').format(n);
