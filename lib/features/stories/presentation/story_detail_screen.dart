import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/supabase_providers.dart';
import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';
import 'report_sheet.dart';
import 'share_story.dart';

class StoryDetailScreen extends ConsumerWidget {
  const StoryDetailScreen({super.key, required this.storyId});
  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(storyDetailProvider(storyId));
    return async.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: e, onRetry: () => ref.invalidate(storyDetailProvider(storyId))),
      ),
      data: (story) => _StoryDetail(story: story),
    );
  }
}

class _StoryDetail extends ConsumerWidget {
  const _StoryDetail({required this.story});
  final Story story;

  void _refresh(WidgetRef ref) {
    ref.invalidate(storyDetailProvider(story.id));
    ref.invalidate(storyUpdatesProvider(story.id));
    ref.invalidate(feedProvider);
  }

  Future<void> _guard(BuildContext context, Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _onMenu(BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(storyRepositoryProvider);
    switch (action) {
      case 'edit':
        await context.push('/story/${story.id}/edit');
        _refresh(ref);
      case 'complete':
        if (await confirmDialog(context,
            title: '¿Se cumplió el objetivo?',
            message: 'La historia se marcará como cumplida y dejará de recibir colaboraciones. '
                'Podés contar el desenlace en una actualización.')) {
          if (!context.mounted) return;
          await _guard(context, () => repo.setStatus(story.id, StoryStatus.completed));
          _refresh(ref);
        }
      case 'close':
        if (await confirmDialog(context,
            title: 'Cerrar historia',
            message: 'Dejará de recibir colaboraciones pero seguirá visible.')) {
          if (!context.mounted) return;
          await _guard(context, () => repo.setStatus(story.id, StoryStatus.closed));
          _refresh(ref);
        }
      case 'reopen':
        await _guard(context, () => repo.setStatus(story.id, StoryStatus.active));
        _refresh(ref);
      case 'delete':
        if (await confirmDialog(context,
            title: 'Eliminar historia',
            message: 'Se borrarán la historia, sus comentarios y registros de aportes. '
                'Esta acción no se puede deshacer.',
            confirm: 'Eliminar',
            destructive: true)) {
          if (!context.mounted) return;
          await _guard(context, () async {
            await repo.delete(story);
            ref.invalidate(feedProvider);
            if (context.mounted) context.pop();
          });
        }
      case 'report':
        await showReportSheet(context, ref, targetType: 'story', targetId: story.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = story;
    final isMine = ref.watch(currentUserIdProvider) == s.authorId;
    final actions = ref.read(storyActionsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: s.imageUrl != null ? 300 : null,
            flexibleSpace: s.imageUrl != null
                ? FlexibleSpaceBar(
                    background: CachedNetworkImage(imageUrl: s.imageUrl!, fit: BoxFit.cover))
                : null,
            actions: [
              IconButton(
                tooltip: 'Compartir',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => shareStory(s),
              ),
              PopupMenuButton<String>(
                onSelected: (v) => _onMenu(context, ref, v),
                itemBuilder: (_) => [
                  if (isMine) ...[
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                    if (s.status == StoryStatus.active) ...[
                      const PopupMenuItem(value: 'complete', child: Text('Marcar objetivo cumplido')),
                      const PopupMenuItem(value: 'close', child: Text('Cerrar historia')),
                    ],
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
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    Chip(avatar: Icon(s.category.icon, size: 18), label: Text(s.category.label)),
                    if (s.status != StoryStatus.active)
                      Chip(
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        label: Text(s.status.label),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Text(s.title,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => context.push('/user/${s.authorId}'),
                    child: Row(children: [
                      AppAvatar(url: s.authorAvatarUrl, alias: s.authorAlias),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('@${s.authorAlias}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            [
                              timeago.format(s.createdAt, locale: 'es'),
                              if (s.location != null) s.location!,
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ]),
                      ),
                    ]),
                  ),
                  if (s.paymentMethod != PaymentMethod.none) ...[
                    const SizedBox(height: 20),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(children: [
                          FundingProgress(
                            raised: s.raisedAmount,
                            goal: s.goalAmount,
                            currency: s.currency,
                            contributors: s.contributorsCount,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Montos informados por quienes colaboraron y confirmados por @${s.authorAlias}.',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (s.acceptsContributions && !isMine) ...[
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => context.push('/story/${s.id}/contribute'),
                              icon: const Icon(Icons.volunteer_activism),
                              label: const Text('Colaborar'),
                            ),
                          ],
                          if (isMine) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await context.push('/story/${s.id}/contributions');
                                _refresh(ref);
                              },
                              icon: const Icon(Icons.fact_check_outlined),
                              label: const Text('Revisar aportes recibidos'),
                            ),
                          ],
                        ]),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SelectableText(s.body,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
                  const SizedBox(height: 16),
                  Row(children: [
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                      onPressed: () => _guard(context, () async {
                        await actions.toggleSupport(s);
                        ref.invalidate(storyDetailProvider(s.id));
                      }),
                      icon: Icon(s.supportedByMe
                          ? Icons.volunteer_activism
                          : Icons.volunteer_activism_outlined),
                      label: Text(s.supportedByMe
                          ? 'Acompañando · ${s.supportsCount}'
                          : 'Acompañar · ${s.supportsCount}'),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: s.savedByMe ? 'Quitar de guardadas' : 'Guardar',
                      onPressed: () => _guard(context, () async {
                        await actions.toggleSave(s);
                        ref.invalidate(storyDetailProvider(s.id));
                      }),
                      icon: Icon(s.savedByMe ? Icons.bookmark : Icons.bookmark_border),
                    ),
                  ]),
                  const Divider(height: 40),
                  _UpdatesSection(story: s, isMine: isMine),
                  const Divider(height: 40),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.chat_bubble_outline),
                    title: Text('Comentarios (${s.commentsCount})'),
                    subtitle: const Text('Dejá unas palabras de aliento'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await context.push('/story/${s.id}/comments');
                      ref.invalidate(storyDetailProvider(s.id));
                    },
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

class _UpdatesSection extends ConsumerWidget {
  const _UpdatesSection({required this.story, required this.isMine});
  final Story story;
  final bool isMine;

  Future<void> _addUpdate(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Contá cómo sigue tu historia'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          maxLength: 5000,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Novedades, avances, el desenlace…'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publicar')),
        ],
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;
    try {
      await ref.read(storyRepositoryProvider).addUpdate(story.id, ctrl.text);
      ref.invalidate(storyUpdatesProvider(story.id));
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final updates = ref.watch(storyUpdatesProvider(story.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Text('Cómo sigue la historia', style: theme.textTheme.titleMedium)),
          if (isMine)
            TextButton.icon(
              onPressed: () => _addUpdate(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Actualizar'),
            ),
        ]),
        const SizedBox(height: 8),
        updates.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text(friendlyError(e)),
          data: (list) => list.isEmpty
              ? Text(
                  isMine
                      ? 'Contale a la comunidad cómo avanza tu situación.'
                      : 'Todavía no hay novedades.',
                  style: theme.textTheme.bodyMedium,
                )
              : Column(children: [
                  for (final u in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(Icons.circle, size: 10, color: theme.colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(DateFormat("d 'de' MMMM, y", 'es').format(u.createdAt.toLocal()),
                                style: theme.textTheme.labelMedium),
                            const SizedBox(height: 4),
                            Text(u.body, style: const TextStyle(height: 1.5)),
                          ]),
                        ),
                      ]),
                    ),
                ]),
        ),
      ],
    );
  }
}
