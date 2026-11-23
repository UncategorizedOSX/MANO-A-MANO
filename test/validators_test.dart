import 'package:flutter_test/flutter_test.dart';
import 'package:mano_a_mano/core/utils/validators.dart';
import 'package:mano_a_mano/features/stories/domain/story.dart';

void main() {
  group('Validators.isAdult', () {
    final today = DateTime(2026, 11, 23);
    test('exactamente 18 años hoy es mayor', () {
      expect(Validators.isAdult(DateTime(2008, 11, 23), now: today), isTrue);
    });
    test('cumple 18 mañana no es mayor', () {
      expect(Validators.isAdult(DateTime(2008, 11, 24), now: today), isFalse);
    });
  });

  group('Validators', () {
    test('password requiere letras y números', () {
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('abcd1234'), isNull);
    });
    test('alias', () {
      expect(Validators.alias('ab'), isNotNull);
      expect(Validators.alias('maría_88'), isNull);
      expect(Validators.alias('con espacio'), isNotNull);
    });
  });

  group('Story', () {
    Map<String, dynamic> row({String status = 'active', String pm = 'link'}) => {
          'id': 's1',
          'author_id': 'u1',
          'author_alias': 'ana',
          'title': 'Necesito ayuda',
          'body': 'Una historia lo bastante larga.',
          'category': 'salud',
          'goal_amount': 1000,
          'raised_amount': 250.5,
          'currency': 'ARS',
          'payment_method': pm,
          'payment_info': 'https://example.com',
          'contributors_count': 3,
          'supports_count': 7,
          'comments_count': 1,
          'status': status,
          'created_at': '2026-11-20T10:00:00Z',
          'supported_by_me': true,
          'saved_by_me': false,
        };

    test('fromMap y progreso', () {
      final s = Story.fromMap(row());
      expect(s.category, StoryCategory.salud);
      expect(s.progress, closeTo(0.2505, 1e-9));
      expect(s.acceptsContributions, isTrue);
      expect(s.supportedByMe, isTrue);
    });

    test('no acepta aportes si está cumplida o sin medio de pago', () {
      expect(Story.fromMap(row(status: 'completed')).acceptsContributions, isFalse);
      expect(Story.fromMap(row(pm: 'none')).acceptsContributions, isFalse);
    });

    test('StoryDraft limpia datos de pago si no hay colecta', () {
      final d = StoryDraft(
        title: ' T ',
        body: 'b',
        category: StoryCategory.otro,
        goalAmount: 10,
        paymentInfo: 'x',
      ).toMap();
      expect(d['goal_amount'], isNull);
      expect(d['payment_info'], isNull);
      expect(d['title'], 'T');
      expect(d['payment_method'], 'none');
    });
  });
}
