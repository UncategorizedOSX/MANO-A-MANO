import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/supabase_providers.dart';
import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/presentation/report_sheet.dart';
import '../data/comment_repository.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/brand/illustration.dart';

class CommentsScreen extends ConsumerStatefulWidget {
  const CommentsScreen({super.key, required this.storyId});
  final String storyId;

  @override
  ConsumerState<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends ConsumerState<CommentsScreen> {
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await ref.read(commentRepositoryProvider).add(widget.storyId, text);
      _ctrl.clear();
      ref.invalidate(commentsProvider(widget.storyId));
      ref.invalidate(feedProvider);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(Comment c) async {
    if (!await confirmDialog(
      context,
      title: 'Eliminar comentario',
      message: '¿Querés eliminarlo?',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(commentRepositoryProvider).delete(c.id);
      ref.invalidate(commentsProvider(widget.storyId));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(commentsProvider(widget.storyId));
    final story = ref.watch(storyDetailProvider(widget.storyId)).value;
    final me = ref.watch(currentUserIdProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Comentarios')),
      body: Column(
        children: [
          Expanded(
            child: comments.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  ErrorView(error: e, onRetry: () => ref.invalidate(commentsProvider(widget.storyId))),
              data: (list) => list.isEmpty
                  ? const EmptyState(
                      illustration: Illustration.acompanar,
                      title: 'Sé la primera persona en comentar',
                      message: 'Una palabra de aliento también es ayuda.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                      itemBuilder: (_, i) {
                        final c = list[i];
                        final canDelete = c.authorId == me || story?.authorId == me;
                        return ListTile(
                          leading: GestureDetector(
                            onTap: () => context.push('/user/${c.authorId}'),
                            child: AppAvatar(url: c.authorAvatarUrl, alias: c.authorAlias),
                          ),
                          title: Row(
                            children: [
                              Text('@${c.authorAlias}', style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(width: 8),
                              Text(
                                timeago.format(c.createdAt, locale: 'es'),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(c.body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) => v == 'delete'
                                ? _delete(c)
                                : showReportSheet(context, ref, targetType: 'comment', targetId: c.id),
                            itemBuilder: (_) => [
                              if (canDelete) const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                              if (c.authorId != me)
                                const PopupMenuItem(value: 'report', child: Text('Denunciar')),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      maxLength: 1000,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Escribí un mensaje de apoyo…',
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Enviar',
                    onPressed: _sending ? null : _send,
                    icon: const Icon(AppIcons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
