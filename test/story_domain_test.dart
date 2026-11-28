import 'package:flutter_test/flutter_test.dart';
import 'package:mano_a_mano/features/stories/data/story_query.dart';
import 'package:mano_a_mano/features/stories/domain/story.dart';

Map<String, dynamic> storyRow({
  String status = 'active',
  String pm = 'link',
  num? goal = 1000,
  num raised = 250.5,
  Object? helpTypes = const ['dinero', 'difusion', 'inventado'],
}) =>
    {
      'id': 's1',
      'author_id': 'u1',
      'author_alias': 'ana',
      'title': 'Necesito ayuda',
      'body': 'Una historia lo bastante larga.',
      'category': 'adultos_mayores',
      'goal_amount': goal,
      'raised_amount': raised,
      'currency': 'ARS',
      'payment_method': pm,
      'payment_info': 'https://example.com',
      'contributors_count': 3,
      'supports_count': 7,
      'comments_count': 1,
      'status': status,
      'urgency_level': 3,
      'urgency_reason': 'Turno en 10 días',
      'help_types': helpTypes,
      'location_text': 'Rosario',
      'created_at': '2026-11-20T10:00:00Z',
      'updated_at': '2026-11-21T10:00:00Z',
      'funding_updated_at': '2026-11-22T10:00:00Z',
      'supported_by_me': true,
      'saved_by_me': false,
    };

void main() {
  group('Story.fromMap', () {
    test('campos de Fase 1', () {
      final s = Story.fromMap(storyRow());
      expect(s.category, StoryCategory.adultos_mayores);
      expect(s.urgency, Urgency.urgent);
      expect(s.urgencyReason, 'Turno en 10 días');
      expect(s.helpTypes, [HelpType.dinero, HelpType.difusion], reason: 'ignora valores desconocidos');
      expect(s.location, 'Rosario');
      expect(s.fundingUpdatedAt, DateTime.utc(2026, 11, 22, 10));
      expect(s.progress, closeTo(0.2505, 1e-9));
    });

    test('categoría desconocida cae en Otros', () {
      expect(Story.fromMap({...storyRow(), 'category': 'animales'}).category, StoryCategory.otros);
    });

    test('las 10 categorías del prompt', () {
      expect(StoryCategory.values.map((c) => c.label), [
        'Salud', 'Alimentación', 'Vivienda', 'Emergencias', 'Familia',
        'Trabajo', 'Educación', 'Infancia', 'Adultos mayores', 'Otros',
      ]);
    });
  });

  group('Necesita colaboración', () {
    test('activa con objetivo no alcanzado', () {
      expect(Story.fromMap(storyRow()).needsFunding, isTrue);
    });
    test('objetivo alcanzado', () {
      expect(Story.fromMap(storyRow(raised: 1000)).needsFunding, isFalse);
    });
    test('sin objetivo fijo sigue necesitando', () {
      expect(Story.fromMap(storyRow(goal: null)).needsFunding, isTrue);
    });
    test('resuelta o sin medio de pago no recibe aportes', () {
      expect(Story.fromMap(storyRow(status: 'completed')).acceptsContributions, isFalse);
      expect(Story.fromMap(storyRow(pm: 'none')).acceptsContributions, isFalse);
    });
  });

  group('StoryDraft.toMap', () {
    test('sin colecta limpia datos de pago', () {
      final d = StoryDraft(
        title: ' Título ',
        body: 'b',
        category: StoryCategory.otros,
        helpTypes: const [HelpType.ropa],
        goalAmount: 10,
        paymentInfo: 'x',
        urgencyReason: '   ',
      ).toMap();
      expect(d['goal_amount'], isNull);
      expect(d['payment_info'], isNull);
      expect(d['urgency_reason'], isNull);
      expect(d['title'], 'Título');
      expect(d['help_types'], ['ropa']);
      expect(d['urgency_level'], 1);
    });

    test('con colecta agrega "dinero" a las formas de ayuda, en orden estable', () {
      final d = StoryDraft(
        title: 't',
        body: 'b',
        category: StoryCategory.salud,
        helpTypes: const [HelpType.difusion, HelpType.alimentos],
        paymentMethod: PaymentMethod.bankAlias,
        paymentInfo: ' mi.alias ',
        urgency: Urgency.soon,
      ).toMap();
      expect(d['help_types'], ['dinero', 'alimentos', 'difusion']);
      expect(d['payment_method'], 'bank_alias');
      expect(d['payment_info'], 'mi.alias');
      expect(d['urgency_level'], 2);
    });
  });

  group('StoryQuery', () {
    test('igualdad por valor (clave de caché)', () {
      expect(const StoryQuery(sort: StorySort.urgency), const StoryQuery(sort: StorySort.urgency));
      expect(const StoryQuery().hashCode, StoryQuery.home.hashCode);
    });
    test('copyWith y limpiar categoría', () {
      final q = const StoryQuery().copyWith(category: StoryCategory.salud, search: 'luz');
      expect(q.isFiltered, isTrue);
      expect(q.copyWith(clearCategory: true).category, isNull);
      expect(q.copyWith(clearCategory: true).search, 'luz');
    });
    test('el orden por defecto es cronológico', () {
      expect(StoryQuery.home.sort, StorySort.recent);
      expect(StoryQuery.home.isFiltered, isFalse);
    });
  });
}
