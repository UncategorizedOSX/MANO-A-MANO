import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/utils/errors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../data/story_providers.dart';
import '../../domain/story.dart';
import '../share_story.dart';
import 'story_badges.dart';

/// Tarjeta del feed: la foto y el relato tienen el protagonismo.
class StoryCard extends ConsumerWidget {
  const StoryCard({super.key, required this.story});
  final Story story;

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
    final s = applyPatch(story, ref.watch(storyPatchesProvider.select((m) => m[story.id])));
    final actions = ref.read(storyActionsProvider);

    return Card(
      child: InkWell(
        onTap: () => context.push('/story/${s.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (s.imageUrl != null)
              AspectRatio(
                aspectRatio: 16 / 10,
                child: CachedNetworkImage(
                  imageUrl: s.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      ColoredBox(color: theme.colorScheme.surfaceContainerHighest),
                  errorWidget: (_, _, _) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    CategoryBadge(category: s.category),
                    if (s.status == StoryStatus.active && s.urgency != Urgency.canWait)
                      UrgencyBadge(urgency: s.urgency),
                    if (s.status != StoryStatus.active) StatusBadge(status: s.status),
                  ]),
                  const SizedBox(height: 12),
                  Text(s.title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 8),
                  Text(s.body,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.45)),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => context.push('/user/${s.authorId}'),
                    child: Row(children: [
                      AppAvatar(url: s.authorAvatarUrl, alias: s.authorAlias, radius: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          [
                            '@${s.authorAlias}',
                            timeago.format(s.createdAt, locale: 'es'),
                            if (s.location != null) s.location!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ]),
                  ),
                  if (s.wantsMoney) ...[
                    const SizedBox(height: 14),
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
                      icon: const Icon(Icons.volunteer_activism, size: 20),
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
                    icon: s.supportedByMe ? Icons.volunteer_activism : Icons.volunteer_activism_outlined,
                    label: s.supportsCount > 0 ? formatCount(s.supportsCount) : 'Acompañar',
                    active: s.supportedByMe,
                    tooltip: s.supportedByMe ? 'Dejar de acompañar' : 'Acompañar',
                    onTap: () => _run(context, () => actions.toggleSupport(s)),
                  ),
                  _ActionButton(
                    icon: Icons.chat_bubble_outline,
                    label: s.commentsCount > 0 ? formatCount(s.commentsCount) : '',
                    tooltip: 'Comentar',
                    onTap: () => context.push('/story/${s.id}/comments'),
                  ),
                  IconButton(
                    tooltip: 'Compartir',
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => shareStory(s),
                  ),
                  IconButton(
                    tooltip: s.savedByMe ? 'Quitar de guardadas' : 'Guardar',
                    icon: Icon(s.savedByMe ? Icons.bookmark : Icons.bookmark_border),
                    color: s.savedByMe ? theme.colorScheme.primary : null,
                    onPressed: () => _run(context, () => actions.toggleSave(s)),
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
  final IconData icon;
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
        icon: Icon(icon, size: 22),
        label: Text(label),
      ),
    );
  }
}
