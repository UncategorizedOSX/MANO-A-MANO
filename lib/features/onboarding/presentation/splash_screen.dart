import 'package:material_ui/material_ui.dart';

/// Marca mientras el router decide a dónde ir. El color coincide con el splash
/// nativo de Android, así no hay salto visual.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.handshake_outlined, size: 84, color: scheme.onPrimary),
          const SizedBox(height: 16),
          Text('MANO A MANO',
              style: TextStyle(
                  color: scheme.onPrimary, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 3)),
        ]),
      ),
    );
  }
}
