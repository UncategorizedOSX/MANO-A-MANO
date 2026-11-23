import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mano_a_mano/core/brand/brand_mark.dart';
import 'package:mano_a_mano/core/supabase_providers.dart';
import 'package:mano_a_mano/core/theme/app_theme.dart';
import 'package:mano_a_mano/features/auth/presentation/alias_screen.dart';
import 'package:mano_a_mano/features/onboarding/data/onboarding_repository.dart';
import 'package:mano_a_mano/features/onboarding/presentation/welcome_screen.dart';
import 'package:mano_a_mano/features/stories/domain/story.dart';
import 'package:mano_a_mano/features/stories/presentation/story_form_screen.dart';
import 'package:mano_a_mano/features/stories/presentation/widgets/story_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;

import 'story_domain_test.dart' show storyRow;

Widget _app(Widget child, {List overrides = const []}) => ProviderScope(
      overrides: [currentUserIdProvider.overrideWithValue('yo'), ...overrides],
      child: MaterialApp(theme: AppTheme.light(), home: child),
    );

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('es_AR');
    timeago.setLocaleMessages('es', timeago.EsMessages());
  });

  testWidgets('StoryCard muestra datos, progreso y "Quiero ayudar"', (tester) async {
    final story = Story.fromMap({...storyRow(), 'image_url': null});
    await tester.pumpWidget(_app(Scaffold(body: SingleChildScrollView(child: StoryCard(story: story)))));

    expect(find.text('Necesito ayuda'), findsOneWidget);
    expect(find.text('Adultos mayores'), findsOneWidget);
    expect(find.text('Urgente'), findsOneWidget);
    expect(find.textContaining('@ana'), findsOneWidget);
    expect(find.textContaining('Rosario'), findsOneWidget);
    await tester.pumpAndSettle(); // la barra de progreso se anima hasta el valor real
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('3 personas colaboraron'), findsOneWidget);
    expect(find.text('Quiero ayudar'), findsOneWidget);
    expect(find.byTooltip('Compartir'), findsOneWidget);
    expect(find.byTooltip('Guardar'), findsOneWidget);
    expect(find.byTooltip('Comentar'), findsOneWidget);
  });

  testWidgets('StoryCard resuelta: sin botón de colaborar y con estado visible', (tester) async {
    final story = Story.fromMap({...storyRow(status: 'completed'), 'image_url': null});
    await tester.pumpWidget(_app(Scaffold(body: SingleChildScrollView(child: StoryCard(story: story)))));
    expect(find.text('Quiero ayudar'), findsNothing);
    expect(find.text('Necesidad resuelta'), findsOneWidget);
  });

  testWidgets('"Contá tu historia" muestra el mensaje y valida antes de publicar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const StoryFormScreen()));
    expect(find.text('Contá tu historia'), findsOneWidget);
    expect(find.textContaining('No necesitás encontrar las palabras perfectas'), findsOneWidget);

    final publish = find.text('Publicar mi historia');
    await tester.scrollUntilVisible(publish, 400, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(publish);
    await tester.pumpAndSettle();
    await tester.tap(publish, warnIfMissed: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Si llegara a llamar al repositorio fallaría: no hay Supabase en el test.
    expect(find.text('Revisá los campos marcados'), findsOneWidget);
    final list = find.byType(Scrollable).first;
    final helpError = find.text('Elegí al menos una forma de ayuda o pedí colaboración económica');
    await tester.scrollUntilVisible(helpError, -300, scrollable: list);
    expect(helpError, findsOneWidget);
    final categoryError = find.text('Elegí una categoría');
    await tester.scrollUntilVisible(categoryError, -300, scrollable: list);
    expect(categoryError, findsOneWidget);
    final titleError = find.text('Título: mínimo 5 caracteres');
    await tester.scrollUntilVisible(titleError, -300, scrollable: list);
    expect(titleError, findsOneWidget);
  });

  testWidgets('Bienvenida: avanza y recuerda que ya se vio', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    late ProviderContainer container;
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: Consumer(builder: (context, ref, _) {
        container = ProviderScope.containerOf(context);
        return MaterialApp(theme: AppTheme.light(), home: const WelcomeScreen());
      }),
    ));
    expect(find.text('Una historia puede cambiar una vida'), findsOneWidget);
    expect(container.read(welcomeSeenProvider), isFalse);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Contá tu historia, sin trámites'), findsOneWidget);

    await container.read(welcomeSeenProvider.notifier).markSeen();
    expect(prefs.getBool('welcome_seen_v1'), isTrue);
  });

  testWidgets('El logo se dibuja y expone su nombre para accesibilidad', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const Scaffold(body: BrandWordmark())));
    expect(find.byType(BrandMark), findsOneWidget);
    expect(find.bySemanticsLabel('MANO A MANO'), findsWidgets);
  });

  testWidgets('Con "quitar animaciones" la barra llega al valor sin animar', (tester) async {
    final story = Story.fromMap({...storyRow(), 'image_url': null});
    await tester.pumpWidget(ProviderScope(
      overrides: [currentUserIdProvider.overrideWithValue('yo')],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: SingleChildScrollView(child: StoryCard(story: story))),
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('Elegí tu alias: valida alias, edad y reglas antes de ir al servidor', (tester) async {
    await tester.pumpWidget(_app(const AliasScreen()));
    expect(find.text('Elegí tu alias'), findsOneWidget);
    expect(find.textContaining('No te pedimos email'), findsOneWidget);

    final enter = find.text('Entrar a MANO A MANO');
    await tester.ensureVisible(enter);
    await tester.tap(enter);
    await tester.pump();
    expect(find.text('Elegí un alias'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'luz_del_sur');
    await tester.ensureVisible(enter);
    await tester.tap(enter);
    await tester.pump();
    // Sin declarar mayoría de edad no avanza (no hay Supabase en el test).
    expect(find.text('MANO A MANO es sólo para personas mayores de 18 años.'), findsOneWidget);

    await tester.tap(find.text('Soy mayor de 18 años'));
    await tester.ensureVisible(enter);
    await tester.tap(enter);
    await tester.pump();
    expect(find.text('Para entrar, aceptá las reglas de la comunidad.'), findsOneWidget);
  });
}
