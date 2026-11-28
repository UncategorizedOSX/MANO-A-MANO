import 'package:material_ui/material_ui.dart';

/// Duraciones y curvas de la marca. Si la persona activó "quitar animaciones"
/// en Android, todas las duraciones pasan a cero.
abstract final class Motion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 650);
  static const curve = Curves.easeOutCubic;
  static const emphasized = Curves.easeOutBack;

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Entrada suave (fundido + leve desplazamiento hacia arriba).
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.delay = Duration.zero, this.offset = 16});
  final Widget child;
  final Duration delay;
  final double offset;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    final total = Motion.medium + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Motion.curve),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, offset * (1 - t)), child: child),
      ),
    );
  }
}

/// Ícono que hace un pequeño "pop" cuando cambia su estado (acompañar, guardar).
class PopIcon extends StatefulWidget {
  const PopIcon({
    super.key,
    required this.active,
    required this.icon,
    required this.activeIcon,
    this.color,
    this.activeColor,
    this.size = 24,
  });
  final bool active;
  final IconData icon;
  final IconData activeIcon;
  final Color? color;
  final Color? activeColor;
  final double size;

  @override
  State<PopIcon> createState() => _PopIconState();
}

class _PopIconState extends State<PopIcon> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.28).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.28, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 60,
    ),
  ]).animate(_c);

  @override
  void didUpdateWidget(PopIcon old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !Motion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    child: AnimatedSwitcher(
      duration: Motion.of(context, Motion.fast),
      transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
      child: Icon(
        widget.active ? widget.activeIcon : widget.icon,
        key: ValueKey(widget.active),
        size: widget.size,
        color: widget.active ? widget.activeColor : widget.color,
      ),
    ),
  );
}

/// Esqueleto con brillo suave para estados de carga.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});
  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest;
    final light = scheme.surfaceContainerLow;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (rect) => LinearGradient(
          colors: [base, light, base],
          stops: const [0.25, 0.5, 0.75],
          begin: Alignment(-2 + 3 * _c.value, -0.3),
          end: Alignment(-1 + 3 * _c.value, 0.3),
        ).createShader(rect),
        child: child,
      ),
    );
  }
}

/// Bloque gris redondeado usado dentro de los esqueletos.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 8});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
