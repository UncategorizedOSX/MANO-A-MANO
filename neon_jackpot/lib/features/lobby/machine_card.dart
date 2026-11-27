import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/neon_theme.dart';
import '../../machines/machine_info.dart';

/// Tarjeta de máquina del lobby: arte procedural propio, borde neón que
/// respira, entrada escalonada y respuesta táctil al presionar.
class MachineCard extends StatefulWidget {
  const MachineCard({super.key, required this.info, required this.index, required this.onTap});

  final MachineInfo info;
  final int index;
  final VoidCallback onTap;

  @override
  State<MachineCard> createState() => _MachineCardState();
}

class _MachineCardState extends State<MachineCard> with TickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat(reverse: true);
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 90 * widget.index), () {
      if (mounted) _intro.forward();
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final [bg, main, accent] = info.colors;
    final intro = CurvedAnimation(parent: _intro, curve: Curves.easeOutBack);

    return AnimatedBuilder(
      animation: Listenable.merge([intro, _glow]),
      builder: (context, child) => Opacity(
        opacity: _intro.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 40 * (1 - intro.value)),
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1,
            duration: const Duration(milliseconds: 120),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: main.withValues(alpha: 0.25 + 0.3 * _glow.value),
                    blurRadius: 18 + 10 * _glow.value,
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          HapticFeedback.mediumImpact();
          widget.onTap();
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(bg, main, 0.25)!, bg, Colors.black],
              ),
              border: Border.all(color: main.withValues(alpha: 0.9), width: 1.6),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _RaysPainter(main, _glow))),
                Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(
                          info.glyph,
                          style: TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                            color: Color.lerp(main, Colors.white, 0.45),
                            shadows: [
                              Shadow(color: main, blurRadius: 18),
                              Shadow(color: accent.withValues(alpha: 0.8), blurRadius: 40),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            child: Text(
                              info.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                                color: NeonColors.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            info.tagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: NeonColors.textDim),
                          ),
                          const SizedBox(height: 8),
                          _PlayButton(color: main),
                        ],
                      ),
                    ),
                  ],
                ),
                if (info.badge != null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: NeonColors.goldGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        info.badge!,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF3A2400)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 30,
    width: double.infinity,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: LinearGradient(colors: [color, Color.lerp(color, NeonColors.violet, 0.5)!]),
      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10)],
    ),
    child: const Text(
      'JUGAR',
      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.white),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  _RaysPainter(this.color, this.anim) : super(repaint: anim);
  final Color color;
  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.36);
    final paint = Paint()..color = color.withValues(alpha: 0.07 + 0.05 * anim.value);
    const rays = 12;
    final rot = anim.value * 0.3;
    for (var i = 0; i < rays; i++) {
      final a = rot + i * 2 * pi / rays;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + cos(a - 0.08) * size.height, c.dy + sin(a - 0.08) * size.height)
        ..lineTo(c.dx + cos(a + 0.08) * size.height, c.dy + sin(a + 0.08) * size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}
