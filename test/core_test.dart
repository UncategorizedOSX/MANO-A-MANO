import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mano_a_mano/core/utils/formatters.dart';
import 'package:mano_a_mano/core/utils/validators.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_AR'));

  group('Validators.isAdult', () {
    final today = DateTime(2026, 11, 23);
    test('cumple 18 hoy: es mayor', () {
      expect(Validators.isAdult(DateTime(2008, 11, 23), now: today), isTrue);
    });
    test('cumple 18 mañana: no es mayor', () {
      expect(Validators.isAdult(DateTime(2008, 11, 24), now: today), isFalse);
    });
    test('29 de febrero', () {
      expect(Validators.isAdult(DateTime(2008, 2, 29), now: DateTime(2026, 3, 1)), isTrue);
    });
  });

  group('Validators', () {
    test('contraseña requiere 8+ con letras y números', () {
      expect(Validators.password('abc123'), isNotNull);
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('abcd1234'), isNull);
    });
    test('alias', () {
      expect(Validators.alias('ab'), isNotNull);
      expect(Validators.alias('maría_88'), isNull);
      expect(Validators.alias('con espacio'), isNotNull);
    });
    test('email', () {
      expect(Validators.email('a@b.co'), isNull);
      expect(Validators.email('sin-arroba'), isNotNull);
    });
  });

  group('Formato argentino', () {
    test('pesos', () {
      expect(formatMoney(12500, 'ARS'), r'$ 12.500');
      expect(formatMoney(1250000.5, 'ARS'), r'$ 1.250.000,50');
      expect(formatMoney(0, 'ARS'), r'$ 0');
    });
    test('fecha y hora', () {
      final d = DateTime(2026, 11, 3, 9, 5);
      expect(formatDate(d), '03/11/2026');
      expect(formatDateTime(d), '03/11/2026 09:05');
    });
  });
}
