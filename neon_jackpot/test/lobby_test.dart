import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:neon_jackpot/app/app.dart';
import 'package:neon_jackpot/machines/machine_catalog.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('el lobby muestra saldo inicial y las seis máquinas', (tester) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: NeonJackpotApp()));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('2.000.000.000'), findsOneWidget);
    for (final m in MachineCatalog.all) {
      expect(find.text(m.name), findsOneWidget);
    }
  });

  testWidgets('tocar una máquina abre su pantalla con la tabla de premios', (tester) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: NeonJackpotApp()));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('NEON SEVEN'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('TABLA DE PREMIOS'), findsOneWidget);
  });
}
