import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/motion/motion.dart';
import '../../../core/supabase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/errors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';
import 'report_sheet.dart';
import 'share_story.dart';
import 'widgets/story_badges.dart';
import 'widgets/story_image.dart';
import '../../../core/theme/app_icons.dart';

class StoryDetailScreen extends ConsumerWidget {
  const StoryDetailScreen({super.key, required this.storyId, this.heroTag});
  final String storyId;

  /// Tag de la foto en la tarjeta de origen (animación Hero).
  final String? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(storyDetailProvider(storyId));
    final patch = ref.watch(storyPatchesProvider.select((m) => m[storyId]));
    return async.when(
      loading: () => const _DetailSkeleton(),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: e, onRetry: () => ref.invalidate(storyDetailProvider(storyId))),
      ),
      data: (story) => _StoryDetail(story: applyPatch(story, patch), heroTag: heroTag),
    );
  }
}

class _StoryDetail extends ConsumerWidget {
  const _StoryDetail({required this.story, this.heroTag});
  final Story story;
  final String? heroTag;

  void _refresh(WidgetRef ref) {
    ref.invalidate(storyDetailProvider(story.id));
    ref.invalidate(storyUpdatesProvider(story.id));
    invalidateStoryLists(ref.invalidate);
  }

  Future<bool> _guard(BuildContext context, Future<void> Function() fn) async {
    try {
      await fn();
      return true;
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
      return false;
    }
  }

  Future<void> _onMenu(BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(storyRepositoryProvider);
    switch (action) {
      case 'edit':
        await context.push('/story/${story.id}/edit');
        _refresh(ref);
      case 'update':
        await _composeUpdate(context, ref, UpdateKind.novedad);
      case 'help':
        await _composeUpdate(context, ref, UpdateKind.ayuda_recibida);
      case 'thanks':
        await _composeUpdate(context, ref, UpdateKind.agradecimiento);
      case 'resolve':
        final msg = await _askText(
          context,
          title: '¡Qué buena noticia!',
          hint: 'Contale a la comunidad cómo se resolvió (opcional)',
          confirm: 'Marcar como resuelta',
          required: false,
        );
        if (msg == null || !context.mounted) return;
        if (await _guard(
          context,
          () => repo.markResolved(
            story.id,
            msg.isEmpty ? '¡La necesidad está resuelta! Gracias a quienes acompañaron.' : msg,
          ),
        )) {
          _refresh(ref);
        }
      case 'close':
        if (await confirmDialog(
          context,
          title: 'Cerrar la solicitud',
          message:
              'La historia seguirá visible, pero dejará de pedir colaboración. '
              'Podés reabrirla cuando quieras.',
        )) {
          if (!context.mounted) return;
          if (await _guard(context, () => repo.setStatus(story.id, StoryStatus.closed))) _refresh(ref);
        }
      case 'reopen':
        if (await _guard(context, () => repo.setStatus(story.id, StoryStatus.active))) _refresh(ref);
      case 'delete':
        if (await confirmDialog(
          context,
          title: 'Eliminar historia',
          message:
              'Se borrarán la historia, sus novedades, comentarios y registros de aportes. '
              'Esta acción no se puede deshacer.',
          confirm: 'Eliminar',
          destructive: true,
        )) {
          if (!context.mounted) return;
          if (await _guard(context, () => repo.delete(story))) {
            invalidateStoryLists(ref.invalidate);
            if (context.mounted) context.pop();
          }
        }
      case 'report':
        await showReportSheet(context, ref, targetType: 'story', targetId: story.id);
    }
  }

  Future<void> _composeUpdate(BuildContext context, WidgetRef ref, UpdateKind kind) async {
    final text = await _askText(
      context,
      title: switch (kind) {
        UpdateKind.ayuda_recibida => 'Contá la ayuda que recibiste',
        UpdateKind.agradecimiento => 'Dejá un agradecimiento',
        _ => 'Publicar una novedad',
      },
      hint: switch (kind) {
        UpdateKind.ayuda_recibida => 'Ej: ya conseguí los medicamentos de este mes',
        UpdateKind.agradecimiento => 'Unas palabras para quienes te acompañaron',
        _ => '¿Cómo sigue tu situación?',
      },
      confirm: 'Publicar',
    );
    if (text == null || text.isEmpty || !context.mounted) return;
    if (await _guard(
      context,
      () => ref.read(storyRepositoryProvider).addUpdate(story.id, text, kind: kind),
    )) {
      ref.invalidate(storyUpdatesProvider(story.id));
      if (context.mounted) showSnack(context, 'Publicado');
    }
  }

  static Future<String?> _askText(
    BuildContext context, {
    required String title,
    required String hint,
    required String confirm,
    bool required = true,
  }) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          minLines: 3,
          maxLength: 5000,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              if (required && ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(confirm),
          ),
        ],
      ),
    );
    final text = ctrl.text.trim();
    ctrl.dispose();
    return ok == true ? text : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = story;
    final isMine = ref.watch(currentUserIdProvider) == s.authorId;
    final actions = ref.read(storyActionsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            stretch: true,
            expandedHeight: s.hasImage
                ? MediaQuery.sizeOf(context).width / StoryImage(story: s).displayAspect
                : null,
            flexibleSpace: s.hasImage
                ? FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: StoryImage(
                      story: s,
                      thumbnail: false,
                      heroTag: heroTag,
                      minAspect: 0.8,
                      maxAspect: 1.91,
                    ),
                  )
                : null,
            actions: [
              IconButton(
                tooltip: 'Compartir',
                icon: const Icon(AppIcons.share),
                onPressed: () => shareStory(s),
              ),
              PopupMenuButton<String>(
                tooltip: 'Más opciones',
                onSelected: (v) => _onMenu(context, ref, v),
                itemBuilder: (_) => [
                  if (isMine) ...[
                    const PopupMenuItem(value: 'edit', child: Text('Editar historia')),
                    const PopupMenuItem(value: 'update', child: Text('Publicar una novedad')),
                    if (s.status == StoryStatus.active) ...[
                      const PopupMenuItem(value: 'help', child: Text('Informar que recibí ayuda')),
                      const PopupMenuItem(value: 'resolve', child: Text('Marcar como resuelta')),
                      const PopupMenuItem(value: 'close', child: Text('Cerrar la solicitud')),
                    ],
                    const PopupMenuItem(value: 'thanks', child: Text('Dejar un agradecimiento')),
                    if (s.status == StoryStatus.closed || s.status == StoryStatus.completed)
                      const PopupMenuItem(value: 'reopen', child: Text('Reabrir')),
                    const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                  ] else
                    const PopupMenuItem(value: 'report', child: Text('Denunciar')),
                ],
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CategoryBadge(category: s.category),
                      StatusBadge(status: s.status),
                      if (s.status == StoryStatus.active)
                        UrgencyBadge(urgency: s.urgency, showDeclared: true),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(s.title, style: AppTheme.display(context, size: 28)),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => context.push('/user/${s.authorId}'),
                    child: Row(
                      children: [
                        AppAvatar(url: s.authorAvatarUrl, alias: s.authorAlias),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('@${s.authorAlias}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text(
                                [
                                  'Publicada el ${formatDate(s.createdAt)}',
                                  if (s.location != null) s.location!,
                                ].join(' · '),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (s.status == StoryStatus.active && s.urgencyReason != null) ...[
                    const SizedBox(height: 16),
                    _InfoBox(icon: AppIcons.urgent, title: 'Por qué es urgente', body: s.urgencyReason!),
                  ],
                  const SizedBox(height: 20),
                  SelectableText(s.body, style: theme.textTheme.bodyLarge?.copyWith(height: 1.65)),
                  const SizedBox(height: 24),
                  Text(
                    'Cómo podés ayudar',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final h in s.helpTypes) Chip(avatar: Icon(h.icon, size: 18), label: Text(h.label)),
                    ],
                  ),
                  if (s.helpDescription != null) ...[
                    const SizedBox(height: 10),
                    Text(s.helpDescription!, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5)),
                  ],
                  if (s.wantsMoney) ...[
                    const SizedBox(height: 20),
                    _FundingCard(story: s, isMine: isMine, onReturn: () => _refresh(ref)),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => _guard(context, () => actions.toggleSupport(s)),
                          icon: PopIcon(
                            active: s.supportedByMe,
                            icon: AppIcons.accompany,
                            activeIcon: AppIcons.accompanyActive,
                          ),
                          label: Text(
                            s.supportedByMe
                                ? 'Acompañando · ${s.supportsCount}'
                                : 'Acompañar · ${s.supportsCount}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        iconSize: 26,
                        tooltip: s.savedByMe ? 'Quitar de guardadas' : 'Guardar',
                        onPressed: () => _guard(context, () => actions.toggleSave(s)),
                        icon: PopIcon(
                          active: s.savedByMe,
                          icon: AppIcons.save,
                          activeIcon: AppIcons.saveActive,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 44),
                  _UpdatesSection(story: s, isMine: isMine),
                  const Divider(height: 44),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(AppIcons.comment, color: scheme.primary),
                    title: Text('Comentarios (${s.commentsCount})'),
                    subtitle: const Text('Dejá unas palabras de aliento'),
                    trailing: const Icon(AppIcons.chevronRight),
                    onTap: () async {
                      await context.push('/story/${s.id}/comments');
                      ref.invalidate(storyDetailProvider(s.id));
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'MANO A MANO no verifica cada historia antes de publicarla. '
                    'Si algo te parece engañoso, denuncialo desde el menú ⋮.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Transparencia: total, cantidad de colaboraciones, objetivo, fecha y estado.
class _FundingCard extends StatelessWidget {
  const _FundingCard({required this.story, required this.isMine, required this.onReturn});
  final Story story;
  final bool isMine;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = story;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FundingProgress(
              raised: s.raisedAmount,
              goal: s.goalAmount,
              currency: s.currency,
              contributors: s.contributorsCount,
            ),
            if (!s.hasGoal)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Sin objetivo fijo', style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 10),
            Text(
              [
                'Estado: ${s.status.label}',
                s.fundingUpdatedAt != null
                    ? 'Actualizado ${formatDateTime(s.fundingUpdatedAt!)}'
                    : 'Todavía sin aportes confirmados',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Sólo suman los aportes que @${s.authorAlias} confirmó haber recibido.',
              style: theme.textTheme.bodySmall,
            ),
            if (s.acceptsContributions && !isMine) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => context.push('/story/${s.id}/contribute'),
                icon: const Icon(AppIcons.accompanyActive),
                label: const Text('Quiero ayudar'),
              ),
            ],
            if (isMine) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () async {
                  await context.push('/story/${s.id}/contributions');
                  onReturn();
                },
                icon: const Icon(AppIcons.review),
                label: const Text('Revisar aportes recibidos'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UpdatesSection extends ConsumerWidget {
  const _UpdatesSection({required this.story, required this.isMine});
  final Story story;
  final bool isMine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final updates = ref.watch(storyUpdatesProvider(story.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cómo sigue la historia',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        updates.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Row(
            children: [
              Expanded(child: Text(friendlyError(e))),
              TextButton(
                onPressed: () => ref.invalidate(storyUpdatesProvider(story.id)),
                child: const Text('Reintentar'),
              ),
            ],
          ),
          data: (list) => list.isEmpty
              ? Text(
                  isMine
                      ? 'Usá el menú ⋮ para contarle a la comunidad cómo avanza tu situación.'
                      : 'Todavía no hay novedades.',
                  style: theme.textTheme.bodyMedium,
                )
              : Column(
                  children: [
                    for (final u in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: theme.colorScheme.secondaryContainer,
                              child: Icon(u.kind.icon, size: 16, color: theme.colorScheme.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${u.kind.label} · ${timeago.format(u.createdAt, locale: 'es')}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(u.body, style: const TextStyle(height: 1.5)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: const [
          Row(
            children: [
              SkeletonBox(width: 80, height: 26, radius: 13),
              SizedBox(width: 8),
              SkeletonBox(width: 90, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: 18),
          SkeletonBox(height: 26),
          SizedBox(height: 8),
          SkeletonBox(width: 220, height: 26),
          SizedBox(height: 22),
          SkeletonBox(height: 14),
          SizedBox(height: 8),
          SkeletonBox(height: 14),
          SizedBox(height: 8),
          SkeletonBox(height: 14),
          SizedBox(height: 8),
          SkeletonBox(width: 200, height: 14),
          SizedBox(height: 28),
          SkeletonBox(height: 120, radius: 22),
        ],
      ),
    ),
  );
}
