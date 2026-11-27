import 'package:material_ui/material_ui.dart';

import '../core/theme/neon_theme.dart';
import 'router.dart';

class NeonJackpotApp extends StatelessWidget {
  const NeonJackpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NEON JACKPOT',
      debugShowCheckedModeBanner: false,
      theme: NeonTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
