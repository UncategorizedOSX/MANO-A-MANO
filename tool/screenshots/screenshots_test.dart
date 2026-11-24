// Genera capturas de pantalla para revisar el diseño SIN backend.
// Usa datos de ejemplo locales que nunca se incluyen en la app.
//
//   flutter test tool/screenshots/screenshots_test.dart --update-goldens
//
// Las imágenes quedan en tool/screenshots/goldens/.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mano_a_mano/core/supabase_providers.dart';
import 'package:mano_a_mano/core/theme/app_theme.dart';
import 'package:mano_a_mano/features/auth/presentation/alias_screen.dart';
import 'package:mano_a_mano/features/auth/presentation/login_screen.dart';
import 'package:mano_a_mano/features/home/presentation/home_shell.dart';
import 'package:mano_a_mano/features/onboarding/presentation/splash_screen.dart';
import 'package:mano_a_mano/features/stories/presentation/widgets/story_card.dart';
import 'package:mano_a_mano/features/onboarding/data/onboarding_repository.dart';
import 'package:mano_a_mano/features/onboarding/presentation/welcome_screen.dart';
import 'package:mano_a_mano/features/stories/data/story_query.dart';
import 'package:mano_a_mano/features/stories/data/story_repository.dart';
import 'package:mano_a_mano/features/stories/domain/story.dart';
import 'package:mano_a_mano/features/stories/presentation/explore_screen.dart';
import 'package:mano_a_mano/features/stories/presentation/story_detail_screen.dart';
import 'package:mano_a_mano/features/stories/presentation/story_form_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;

final _now = DateTime.now();

Map<String, dynamic> _row(String id, String title, String body, String category,
        {int urgency = 1, String pm = 'none', num? goal, num raised = 0, int supports = 0,
        int contributors = 0, List<String> help = const ['difusion'], String status = 'active',
        String? location, String? reason, int hoursAgo = 2}) =>
    {
      'id': id,
      'author_id': 'autor-$id',
      'author_alias': ['lucia.r', 'marcos_gz', 'abuela.ines', 'pablo.dj'][id.hashCode % 4],
      'title': title,
      'body': body,
      'category': category,
      'goal_amount': goal,
      'raised_amount': raised,
      'currency': 'ARS',
      'payment_method': pm,
      'payment_info': pm == 'none' ? null : 'lucia.ayuda.mp',
      'contributors_count': contributors,
      'supports_count': supports,
      'comments_count': supports ~/ 3,
      'status': status,
      'urgency_level': urgency,
      'urgency_reason': reason,
      'help_types': help,
      'location_text': location,
      'created_at': _now.subtract(Duration(hours: hoursAgo)).toUtc().toIso8601String(),
      'updated_at': _now.toUtc().toIso8601String(),
      'funding_updated_at': raised > 0 ? _now.subtract(const Duration(hours: 1)).toUtc().toIso8601String() : null,
      'supported_by_me': id == '2',
      'saved_by_me': id == '1',
    };

final _stories = [
  _row('1', 'Necesito ayuda para el tratamiento de mi mamá',
      'Mi mamá tiene 68 años y le indicaron un tratamiento que la obra social no cubre completo. '
          'Trabajo medio día para poder acompañarla y no llego a cubrir los medicamentos de este mes.',
      'salud', urgency: 3, pm: 'bank_alias', goal: 450000, raised: 186500, supports: 42, contributors: 17,
      help: ['dinero', 'medicamentos', 'difusion'], location: 'Rosario, Santa Fe',
      reason: 'El próximo ciclo empieza el 2 de diciembre'),
  _row('2', 'Busco trabajo de carpintería o mantenimiento',
      'Soy carpintero hace 20 años. Me quedé sin trabajo cuando cerró el taller. Hago muebles a medida, '
          'arreglos y mantenimiento general. Cualquier changa me ayuda.',
      'trabajo', urgency: 2, supports: 15, help: ['trabajo', 'difusion'], location: 'La Plata', hoursAgo: 20),
  _row('3', 'Se inundó nuestra casa y perdimos casi todo',
      'Con la tormenta del sábado entró el agua a la casa. Estamos bien, pero perdimos colchones, ropa '
          'de los chicos y la heladera.',
      'emergencias', urgency: 3, pm: 'link', supports: 88, contributors: 31, raised: 240000,
      help: ['dinero', 'ropa', 'alimentos'], location: 'Quilmes', hoursAgo: 30),
];

/// Repositorio que nunca responde: muestra los estados de carga.
class _LoadingRepo extends _DemoRepo {
  @override
  Future<List<Story>> fetchFeed(StoryQuery query, {required int page}) => Completer<List<Story>>().future;
}

class _DemoRepo extends StoryRepository {
  _DemoRepo()
      : super(SupabaseClient('http://localhost', 'demo',
            authOptions: const AuthClientOptions(autoRefreshToken: false)));
  List<Story> get _all => _stories.map(Story.fromMap).toList();

  @override
  Future<List<Story>> fetchFeed(StoryQuery query, {required int page}) async => page > 0 ? [] : _all;
  @override
  Future<Story> fetchById(String id) async => _all.firstWhere((s) => s.id == id);
  @override
  Future<List<StoryUpdate>> fetchUpdates(String storyId) async => [
        StoryUpdate.fromMap({
          'id': 'u1',
          'body': '¡Gracias! Con lo que juntamos ya compramos la primera caja de medicamentos.',
          'kind': 'ayuda_recibida',
          'created_at': _now.subtract(const Duration(hours: 5)).toUtc().toIso8601String(),
        }),
      ];
}

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await loader.load();
  }

  await load('NunitoSans', [
    for (final w in ['Regular', 'SemiBold', 'Bold', 'ExtraBold']) 'assets/fonts/NunitoSans-$w.ttf',
  ]);
  await load('Fraunces', ['assets/fonts/Fraunces-SemiBold.ttf', 'assets/fonts/Fraunces-Bold.ttf']);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  await load('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  final pubCache = Platform.environment['PUB_CACHE'] ?? '${Platform.environment['HOME']}/.pub-cache';
  final lucide = Directory('$pubCache/hosted/pub.dev')
      .listSync()
      .whereType<Directory>()
      .lastWhere((d) => d.path.contains('lucide_icons_flutter-'))
      .path;
  await load('packages/lucide_icons_flutter/Lucide', ['$lucide/assets/lucide.ttf']);
  await load('packages/lucide_icons_flutter/Lucide600', ['$lucide/assets/build_font/LucideVariable-w600.ttf']);
}

Future<void> _shot(WidgetTester tester, String name, Widget screen,
    {bool settle = true, StoryRepository? repo, bool dark = false}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      currentUserIdProvider.overrideWithValue('yo'),
      storyRepositoryProvider.overrideWithValue(repo ?? _DemoRepo()),
      sharedPrefsProvider.overrideWithValue(prefs),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('es', 'AR'),
      home: screen,
    ),
  ));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 900));
    // Deja terminar decodificaciones asíncronas reales (p. ej. el blurhash).
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  // Vacía temporizadores pendientes (reintentos de descarga, animaciones infinitas).
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(minutes: 1));
}

void main() {
  setUpAll(() async {
    // La caché de imágenes pide un directorio temporal al sistema (no existe en tests).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.createTempSync('mam_shots').path,
    );
    await initializeDateFormatting('es');
    await initializeDateFormatting('es_AR');
    timeago.setLocaleMessages('es', timeago.EsMessages());
    await _loadFonts();
  });

  testWidgets('00 splash', (t) => _shot(t, '00_splash', const SplashScreen()));
  testWidgets('06 login', (t) => _shot(t, '06_login', const LoginScreen()));
  testWidgets('09 alias', (t) => _shot(t, '09_alias', const AliasScreen()));
  testWidgets('10 oscuro inicio', (t) => _shot(t, '10_oscuro_inicio', const HomeShell(), dark: true));
  testWidgets('11 oscuro alias', (t) => _shot(t, '11_oscuro_alias', const AliasScreen(), dark: true));
  testWidgets('07 cargando', (t) => _shot(t, '07_cargando', const HomeShell(), settle: false, repo: _LoadingRepo()));
  // Estado de carga de una foto: se ve el blurhash con la proporción real.
  // (La URL no existe a propósito: en las capturas no se usan fotos de ejemplo.)
  testWidgets('08 foto cargando', (t) => _shot(
        t,
        '08_foto_cargando',
        Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: StoryCard(
                story: Story.fromMap({
                  ..._stories[2],
                  'image_url': 'https://storage.invalid/autor/foto.jpg',
                  'image_thumb_url': 'https://storage.invalid/autor/foto_t.jpg',
                  'image_blurhash': 'LKO2:N%2Tw=w]~RBVZRi};RPxuwH',
                  'image_aspect': 1.333,
                }),
              ),
            ),
          ),
        ),
        settle: false,
      ));
  testWidgets('01 bienvenida', (t) => _shot(t, '01_bienvenida', const WelcomeScreen()));
  testWidgets('02 inicio', (t) => _shot(t, '02_inicio', const HomeShell()));
  testWidgets('03 explorar', (t) => _shot(t, '03_explorar', const ExploreScreen()));
  testWidgets('04 detalle', (t) => _shot(t, '04_detalle', const StoryDetailScreen(storyId: '1')));
  testWidgets('05 conta tu historia', (t) => _shot(t, '05_conta_tu_historia', const StoryFormScreen()));
}
