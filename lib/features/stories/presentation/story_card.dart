import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/utils/errors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../domain/story.dart';
import 'share_story.dart';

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
    final s = story;
    final actions = ref.read(storyActionsProvider);

    return Card(
      child: InkWell(
        onTap: () => context.push('/story/${s.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Autor
            ListTile(
              onTap: () => context.push('/user/${s.authorId}'),
              leading: AppAvatar(url: s.authorAvatarUrl, alias: s.authorAlias),
              title: Text('@${s.authorAlias}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text([
                timeago.format(s.createdAt, locale: 'es'),
                if (s.location != null) s.location!,
              ].join(' · ')),
              trailing: _CategoryChip(category: s.category),
            ),
            if (s.imageUrl != null)
              AspectRatio(
                aspectRatio: 4 / 3,
                child: CachedNetworkImage(
                  imageUrl: s.imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      ColoredBox(color: theme.colorScheme.surfaceContainerHighest),
                  errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (s.status == StoryStatus.completed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Chip(
                        avatar: const Icon(Icons.celebration_outlined, size: 18),
                        label: Text(s.status.label),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  Text(s.title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700, height: 1.2)),
                  const SizedBox(height: 8),
                  Text(s.body,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
                  if (s.paymentMethod != PaymentMethod.none) ...[
                    const SizedBox(height: 14),
                    FundingProgress(
                      raised: s.raisedAmount,
                      goal: s.goalAmount,
                      currency: s.currency,
                      contributors: s.contributorsCount,
                      compact: true,
                    ),
                  ],
                ],
              ),
            ),
            // Acciones
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 8, 8),
              child: Row(
                children: [
                  _ActionButton(
                    icon: s.supportedByMe ? Icons.volunteer_activism : Icons.volunteer_activism_outlined,
                    label: s.supportsCount > 0 ? formatCount(s.supportsCount) : 'Acompañar',
                    active: s.supportedByMe,
                    tooltip: 'Acompañar',
                    onTap: () => _run(context, () => actions.toggleSupport(s)),
                  ),
                  _ActionButton(
                    icon: Icons.chat_bubble_outline,
                    label: s.commentsCount > 0 ? formatCount(s.commentsCount) : 'Comentar',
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
                  const Spacer(),
                  if (s.acceptsContributions)
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                      onPressed: () => context.push('/story/${s.id}/contribute'),
                      child: const Text('Colaborar'),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final StoryCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(category.icon, size: 14, color: scheme.onSecondaryContainer),
        const SizedBox(width: 4),
        Text(category.label,
            style: TextStyle(fontSize: 12, color: scheme.onSecondaryContainer)),
      ]),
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
    final color = active ? Theme.of(context).colorScheme.primary : null;
    return Tooltip(
      message: tooltip,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 22),
        label: Text(label),
      ),
    );
  }
}
