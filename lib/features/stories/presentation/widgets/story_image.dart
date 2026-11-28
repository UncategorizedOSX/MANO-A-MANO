import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_icons.dart';
import '../../domain/story.dart';

/// Foto real subida por quien cuenta la historia.
///
/// * Reserva el espacio con la proporción real (sin saltos de diseño).
/// * Muestra el blurhash mientras descarga.
/// * En el feed usa la miniatura; en el detalle, la versión completa con la
///   miniatura (ya en caché) como paso intermedio.
/// * Decodifica al tamaño en pantalla para ahorrar memoria.
class StoryImage extends StatelessWidget {
  const StoryImage({
    super.key,
    required this.story,
    this.thumbnail = true,
    this.heroTag,
    this.minAspect = 0.8,
    this.maxAspect = 1.91,
    this.borderRadius,
  });

  final Story story;
  final bool thumbnail;
  final Object? heroTag;
  final double minAspect;
  final double maxAspect;
  final BorderRadius? borderRadius;

  /// Proporción a mostrar: la real, acotada entre vertical 4:5 y horizontal 1.91:1.
  double get displayAspect => (story.imageAspect ?? 4 / 3).clamp(minAspect, maxAspect);

  @override
  Widget build(BuildContext context) {
    if (!story.hasImage) return const SizedBox.shrink();
    Widget image = AspectRatio(
      aspectRatio: displayAspect,
      child: LayoutBuilder(
        builder: (context, c) {
          final dpr = MediaQuery.devicePixelRatioOf(context);
          final cacheWidth = (c.maxWidth * dpr).round();
          final thumbUrl = story.imageThumbUrl ?? story.imageUrl!;
          final url = thumbnail ? thumbUrl : story.imageUrl!;
          return Stack(
            fit: StackFit.expand,
            children: [
              _Placeholder(blurHash: story.imageBlurHash),
              CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: cacheWidth,
                fadeInDuration: Motion.of(context, Motion.medium),
                fadeOutDuration: Duration.zero,
                placeholder: (_, _) => !thumbnail && url != thumbUrl
                    ? CachedNetworkImage(
                        imageUrl: thumbUrl,
                        fit: BoxFit.cover,
                        memCacheWidth: cacheWidth,
                        fadeInDuration: Duration.zero,
                        placeholder: (_, _) => const SizedBox.shrink(),
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      )
                    : const SizedBox.shrink(),
                errorWidget: (_, _, _) => const _Broken(),
              ),
            ],
          );
        },
      ),
    );
    if (borderRadius != null) image = ClipRRect(borderRadius: borderRadius!, child: image);
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);
    return Semantics(image: true, label: 'Foto de la historia "${story.title}"', child: image);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.blurHash});
  final String? blurHash;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    if (blurHash == null) return ColoredBox(color: color);
    return Image(
      image: BlurHashImage(blurHash!),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(color: color),
    );
  }
}

class _Broken extends StatelessWidget {
  const _Broken();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(child: Icon(AppIcons.brokenImage, color: scheme.onSurfaceVariant, size: 32)),
    );
  }
}
