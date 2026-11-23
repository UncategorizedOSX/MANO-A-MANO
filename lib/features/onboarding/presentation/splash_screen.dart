import 'package:material_ui/material_ui.dart';

import '../../../core/brand/brand_mark.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_theme.dart';

/// Continúa el splash nativo (mismo verde y mismo isotipo) y lo anima:
/// los dos trazos se dibujan y aparece el nombre.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return Scaffold(
      backgroundColor: AppColors.deepGreen,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduced ? 1 : 0.0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandMark(size: 108, onDark: true, progress: 0.35 + 0.65 * t),
              const SizedBox(height: 18),
              Opacity(
                opacity: ((t - 0.5) * 2).clamp(0, 1),
                child: const Text(
                  'MANO A MANO',
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    color: AppColors.warmWhite,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
