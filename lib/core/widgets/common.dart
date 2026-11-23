import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../brand/illustration.dart';
import '../motion/motion.dart';
import '../theme/app_theme.dart';
import '../utils/errors.dart';
import '../utils/formatters.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.url, required this.alias, this.radius = 18});
  final String? url;
  final String alias;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final px = (radius * 2 * MediaQuery.devicePixelRatioOf(context)).round();
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.secondaryContainer,
      backgroundImage: url != null ? ResizeImage(CachedNetworkImageProvider(url!), width: px) : null,
      child: url == null
          ? Text(
              alias.isEmpty ? '?' : alias.characters.first.toUpperCase(),
              style: TextStyle(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.9,
              ),
            )
          : null,
    );
  }
}

/// Progreso de la colecta. La barra se llena al aparecer y anima cada cambio.
/// Sólo refleja aportes confirmados: nunca se inventan montos.
class FundingProgress extends StatelessWidget {
  const FundingProgress({
    super.key,
    required this.raised,
    required this.goal,
    required this.currency,
    required this.contributors,
    this.compact = false,
  });

  final double raised;
  final double? goal;
  final String currency;
  final int contributors;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasGoal = goal != null && goal! > 0;
    final pct = hasGoal ? raised / goal! : 0.0;
    final reached = pct >= 1;
    final duration = Motion.of(context, Motion.slow);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatMoney(raised, currency),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 17 : 22,
                        color: scheme.onSurface,
                      ),
                    ),
                    if (hasGoal)
                      TextSpan(
                        text: '  de ${formatMoney(goal!, currency)}',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ),
            if (hasGoal)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct),
                duration: duration,
                curve: Motion.curve,
                builder: (_, v, _) => Text(
                  '${(v * 100).floor()}%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        if (hasGoal) ...[
          const SizedBox(height: 8),
          Semantics(
            label: 'Reunido ${(pct * 100).floor()} por ciento del objetivo',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: compact ? 8 : 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: scheme.surfaceContainerHighest),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: pct.clamp(0, 1).toDouble()),
                      duration: duration,
                      curve: Motion.curve,
                      builder: (_, v, _) => FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: v,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              colors: [
                                AppColors.deepGreen,
                                reached ? AppColors.softGreen : AppColors.deepGreen.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          contributors == 0
              ? 'Todavía sin colaboraciones confirmadas'
              : contributors == 1
              ? '1 persona colaboró'
              : '$contributors personas colaboraron',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Estado vacío con ilustración propia y mensaje humano.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.illustration, this.icon, required this.title, this.message, this.action});
  final Illustration? illustration;
  final IconData? icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (illustration != null)
                IllustrationView(illustration!, height: 150)
              else if (icon != null)
                Icon(icon, size: 56, color: theme.colorScheme.primary.withValues(alpha: 0.7)),
              const SizedBox(height: 20),
              Text(title, style: AppTheme.display(context, size: 22), textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: 24), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    illustration: Illustration.sinConexion,
    title: 'No pudimos cargar esto',
    message: friendlyError(error),
    action: onRetry == null
        ? null
        : OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(160, 48)),
            onPressed: onRetry,
            child: const Text('Reintentar'),
          ),
  );
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Confirmar',
  bool destructive = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  minimumSize: const Size(0, 44),
                )
              : FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return res ?? false;
}
