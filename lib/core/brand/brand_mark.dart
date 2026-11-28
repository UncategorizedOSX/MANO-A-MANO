import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Isotipo de MANO A MANO dibujado en vector: dos trazos que se cruzan
/// abajo (dos manos) y forman un corazón abierto arriba.
/// Mismo trazado que assets/brand/logo.svg.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40, this.onDark = false, this.progress = 1});

  final double size;

  /// Sobre fondo verde: el trazo principal pasa a blanco cálido.
  final bool onDark;

  /// 0..1 — permite dibujar el logo progresivamente (splash).
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // En modo oscuro el trazo principal pasa a blanco cálido para mantener el contraste.
    final light = !onDark && theme.brightness == Brightness.light;
    final bg = onDark ? AppColors.deepGreen : theme.scaffoldBackgroundColor;
    return Semantics(
      label: 'MANO A MANO',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _BrandPainter(
          gap: bg,
          main: light ? AppColors.deepGreen : AppColors.warmWhite,
          accent: AppColors.softGreen,
          progress: progress,
        ),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  _BrandPainter({required this.gap, required this.main, required this.accent, required this.progress});
  final Color gap;
  final Color main;
  final Color accent;
  final double progress;

  static Path _soft() => Path()
    ..moveTo(43, 105)
    ..cubicTo(50, 101, 56, 97, 60, 94)
    ..cubicTo(80, 80, 103, 64, 103, 42)
    ..cubicTo(103, 27, 92, 17, 79, 17)
    ..cubicTo(71, 17, 66, 21, 63.5, 27);

  static Path _deep() => Path()
    ..moveTo(77, 105)
    ..cubicTo(70, 101, 64, 97, 60, 94)
    ..cubicTo(40, 80, 17, 64, 17, 42)
    ..cubicTo(17, 27, 28, 17, 41, 17)
    ..cubicTo(49, 17, 54, 21, 56.5, 27);

  Path _partial(Path p) {
    if (progress >= 1) return p;
    final out = Path();
    for (final m in p.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * progress.clamp(0, 1)), Offset.zero);
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    canvas.scale(size.width / 120, size.height / 120);
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final soft = _partial(_soft());
    final deep = _partial(_deep());
    canvas.drawPath(soft, stroke(accent, 12));
    canvas.drawPath(deep, stroke(gap, 20));
    canvas.drawPath(deep, stroke(main, 12));
  }

  @override
  bool shouldRepaint(_BrandPainter old) =>
      old.progress != progress || old.gap != gap || old.main != main || old.accent != accent;
}

/// Logotipo completo: isotipo + "MANO A MANO" (la "A" central en verde suave).
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.markSize = 30, this.fontSize = 19, this.onDark = false});
  final double markSize;
  final double fontSize;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark || Theme.of(context).brightness == Brightness.dark
        ? AppColors.warmWhite
        : AppColors.deepGreen;
    final style = TextStyle(
      fontFamily: AppTheme.bodyFont,
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: fontSize * 0.16,
      color: color,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: markSize, onDark: onDark),
        SizedBox(width: markSize * 0.35),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'MANO '),
              TextSpan(
                text: 'A',
                style: style.copyWith(color: AppColors.softGreen),
              ),
              const TextSpan(text: ' MANO'),
            ],
          ),
          style: style,
        ),
      ],
    );
  }
}
