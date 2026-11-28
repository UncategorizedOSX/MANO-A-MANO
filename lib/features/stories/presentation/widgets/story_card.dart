import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/motion/motion.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/utils/errors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../data/story_providers.dart';
import '../../domain/story.dart';
import '../share_story.dart';
import 'story_badges.dart';
import 'story_image.dart';

/// Tarjeta del feed: la persona, su foto real y su relato son protagonistas.
class StoryCard extends ConsumerWidget {
  const StoryCard({super.key, required this.story, this.heroScope = 'feed'});
  final Story story;

  /// Identifica la lista que contiene la tarjeta, para que la animación Hero
  /// de la foto sea única aunque la misma historia aparezca en varias listas.
  final String heroScope;

  static String heroTagFor(String scope, String storyId) => 'story-image:$scope:$storyId';

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = applyPatch(story, ref.watch(storyPatchesProvider.select((m) => m[story.id])));
    final actions = ref.read(storyActionsProvider);
    final heroTag = heroTagFor(heroScope, s.id);
    void open() => context.push('/story/${s.id}', extra: s.hasImage ? heroTag : null);

    return Card(
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Autor
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => context.push('/user/${s.authorId}'),
                    child: AppAvatar(url: s.authorAvatarUrl, alias: s.authorAlias, radius: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@${s.authorAlias}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          [
                            timeago.format(s.createdAt, locale: 'es'),
                            if (s.location != null) s.location!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  CategoryBadge(category: s.category),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            if (s.hasImage) StoryImage(story: s, heroTag: heroTag),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((s.status == StoryStatus.active && s.urgency != Urgency.canWait) ||
                      s.status != StoryStatus.active) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (s.status == StoryStatus.active) UrgencyBadge(urgency: s.urgency),
                        if (s.status != StoryStatus.active) StatusBadge(status: s.status),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text(
                    s.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.22,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.body,
                    maxLines: s.hasImage ? 3 : 5,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: scheme.onSurface.withValues(alpha: 0.82),
                    ),
                  ),
                  if (s.wantsMoney) ...[
                    const SizedBox(height: 16),
                    FundingProgress(
                      raised: s.raisedAmount,
                      goal: s.goalAmount,
                      currency: s.currency,
                      contributors: s.contributorsCount,
                      compact: true,
                    ),
                  ],
                  if (s.acceptsContributions) ...[
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: () => context.push('/story/${s.id}/contribute'),
                      icon: const Icon(AppIcons.help, size: 20),
                      label: const Text('Quiero ayudar'),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ActionButton(
                    tooltip: s.supportedByMe ? 'Dejar de acompañar' : 'Acompañar',
                    label: s.supportsCount > 0 ? formatCount(s.supportsCount) : 'Acompañar',
                    active: s.supportedByMe,
                    icon: PopIcon(
                      active: s.supportedByMe,
                      icon: AppIcons.accompany,
                      activeIcon: AppIcons.accompanyActive,
                      color: scheme.onSurfaceVariant,
                      activeColor: scheme.primary,
                    ),
                    onTap: () => _run(context, () => actions.toggleSupport(s)),
                  ),
                  _ActionButton(
                    tooltip: 'Comentar',
                    label: s.commentsCount > 0 ? formatCount(s.commentsCount) : '',
                    icon: Icon(AppIcons.comment, color: scheme.onSurfaceVariant),
                    onTap: () => context.push('/story/${s.id}/comments'),
                  ),
                  IconButton(
                    tooltip: 'Compartir',
                    color: scheme.onSurfaceVariant,
                    icon: const Icon(AppIcons.share),
                    onPressed: () => shareStory(s),
                  ),
                  IconButton(
                    tooltip: s.savedByMe ? 'Quitar de guardadas' : 'Guardar',
                    onPressed: () => _run(context, () => actions.toggleSave(s)),
                    icon: PopIcon(
                      active: s.savedByMe,
                      icon: AppIcons.save,
                      activeIcon: AppIcons.saveActive,
                      color: scheme.onSurfaceVariant,
                      activeColor: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tooltip,
    this.active = false,
  });
  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final String tooltip;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: active ? scheme.primary : scheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(48, 48),
        ),
        onPressed: onTap,
        icon: icon,
        label: Text(label),
      ),
    );
  }
}

/// Esqueleto con la forma de una tarjeta, mientras carga la lista.
class StoryCardSkeleton extends StatelessWidget {
  const StoryCardSkeleton({super.key, this.withImage = true});
  final bool withImage;

  @override
  Widget build(BuildContext context) => Card(
    child: Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                SkeletonBox(width: 38, height: 38, radius: 19),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 110, height: 12),
                    SizedBox(height: 6),
                    SkeletonBox(width: 160, height: 10),
                  ],
                ),
              ],
            ),
          ),
          if (withImage)
            const AspectRatio(
              aspectRatio: 4 / 3,
              child: SkeletonBox(height: double.infinity, radius: 0),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 240, height: 18),
                SizedBox(height: 10),
                SkeletonBox(height: 12),
                SizedBox(height: 6),
                SkeletonBox(height: 12),
                SizedBox(height: 6),
                SkeletonBox(width: 180, height: 12),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class StoryListSkeleton extends StatelessWidget {
  const StoryListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.only(top: 4),
    children: const [StoryCardSkeleton(), StoryCardSkeleton(withImage: false)],
  );
}
