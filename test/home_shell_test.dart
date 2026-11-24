import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mano_a_mano/core/supabase_providers.dart';
import 'package:mano_a_mano/core/theme/app_theme.dart';
import 'package:mano_a_mano/features/home/presentation/home_shell.dart';
import 'package:mano_a_mano/features/stories/data/story_query.dart';
import 'package:mano_a_mano/features/stories/data/story_repository.dart';
import 'package:mano_a_mano/features/stories/domain/story.dart';
import 'package:mano_a_mano/features/stories/presentation/explore_screen.dart';
import 'package:mano_a_mano/features/stories/presentation/feed_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;

class _EmptyRepo extends StoryRepository {
  _EmptyRepo()
      : super(SupabaseClient('http://localhost', 'test',
            authOptions: const AuthClientOptions(autoRefreshToken: false)));
  @override
  Future<List<Story>> fetchFeed(StoryQuery query, {required int page}) async => [];
}

/// Opacidad realmente pintada de una pestaña (no la opacidad "objetivo").
double _paintedOpacity(WidgetTester tester, Type screen) {
  final ro = tester.renderObject(find.byType(screen, skipOffstage: false));
  var node = ro.parent;
  while (node != null) {
    if (node is RenderAnimatedOpacity) return node.opacity.value;
    node = node.parent;
  }
  fail('No se encontró la opacidad de $screen');
}

Finder _nav(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    timeago.setLocaleMessages('es', timeago.EsMessages());
  });

  testWidgets('volver a una pestaña anterior la muestra (la otra no queda congelada encima)', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUserIdProvider.overrideWithValue('yo'),
        storyRepositoryProvider.overrideWithValue(_EmptyRepo()),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: const HomeShell()),
    ));
    await tester.pumpAndSettle();

    await tester.tap(_nav('Explorar'));
    await tester.pumpAndSettle();
    expect(_paintedOpacity(tester, ExploreScreen), 1.0);

    await tester.tap(_nav('Inicio'));
    await tester.pumpAndSettle();
    expect(_paintedOpacity(tester, FeedScreen), 1.0);
    expect(_paintedOpacity(tester, ExploreScreen), 0.0,
        reason: 'Explorar debe desvanecerse por completo al volver a Inicio');

    // Ida y vuelta varias veces seguidas.
    for (var i = 0; i < 3; i++) {
      await tester.tap(_nav('Explorar'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(_nav('Inicio'));
    }
    await tester.pumpAndSettle();
    expect(_paintedOpacity(tester, ExploreScreen), 0.0);
    expect(_paintedOpacity(tester, FeedScreen), 1.0);
  });
}
