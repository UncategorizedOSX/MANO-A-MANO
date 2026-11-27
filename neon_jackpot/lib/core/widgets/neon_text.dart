import 'package:material_ui/material_ui.dart';

import '../theme/neon_theme.dart';

/// Texto con resplandor neón.
class NeonText extends StatelessWidget {
  const NeonText(
    this.text, {
    super.key,
    this.color = NeonColors.magenta,
    this.size = 18,
    this.weight = FontWeight.w900,
  });

  final String text;
  final Color color;
  final double size;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: size * 0.08,
      color: Color.lerp(color, Colors.white, 0.55),
      shadows: [
        Shadow(color: color, blurRadius: size * 0.35),
        Shadow(color: color.withValues(alpha: 0.7), blurRadius: size * 0.9),
      ],
    ),
  );
}

/// Texto con degradado dorado metálico.
class GoldText extends StatelessWidget {
  const GoldText(this.text, {super.key, this.size = 28});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: NeonColors.goldGradient.createShader,
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        letterSpacing: size * 0.06,
        color: Colors.white,
        shadows: const [Shadow(color: Color(0x88FFB000), blurRadius: 16)],
      ),
    ),
  );
}
