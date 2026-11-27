import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/neon_theme.dart';

/// Fondo animado: degradado azul profundo, halos violeta y partículas de luz.
/// Un único CustomPainter + AnimationController (barato en GPU).
class NeonBackground extends StatefulWidget {
  const NeonBackground({super.key, required this.child, this.tint = NeonColors.violet});

  final Widget child;
  final Color tint;

  @override
  State<NeonBackground> createState() => _NeonBackgroundState();
}

class _NeonBackgroundState extends State<NeonBackground> with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  final _particles = List.generate(40, (i) {
    final r = Random(i * 7919);
    return (r.nextDouble(), r.nextDouble(), 0.6 + r.nextDouble() * 1.8, r.nextDouble());
  });

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BgPainter(_ctrl, _particles, widget.tint), child: widget.child);
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.anim, this.particles, this.tint) : super(repaint: anim);

  final Animation<double> anim;
  final List<(double, double, double, double)> particles;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [NeonColors.deepBlue, NeonColors.night, Color(0xFF02030A)],
        ).createShader(rect),
    );
    final t = anim.value * 2 * pi;
    void halo(double cx, double cy, double radius, Color c) {
      final center = Offset(cx * size.width, cy * size.height);
      canvas.drawCircle(
        center,
        radius * size.width,
        Paint()
          ..shader = RadialGradient(colors: [c.withValues(alpha: 0.35), c.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: center, radius: radius * size.width)),
      );
    }

    halo(0.15 + 0.08 * sin(t), 0.12, 0.8, tint);
    halo(0.9 - 0.06 * cos(t), 0.55, 0.7, NeonColors.magenta);
    halo(0.3, 0.95 + 0.03 * sin(t * 2), 0.6, NeonColors.cyan);

    final p = Paint();
    for (final (x, y, r, phase) in particles) {
      final yy = (y - anim.value * 0.25 * (r / 2.4)) % 1.0;
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * sin(t * 3 + phase * 12));
      p.color = Color.lerp(NeonColors.gold, NeonColors.cyan, phase)!.withValues(alpha: 0.55 * twinkle);
      canvas.drawCircle(Offset(x * size.width, yy * size.height), r, p);
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => false;
}
