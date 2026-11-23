import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/supabase_providers.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../../stories/presentation/report_sheet.dart';
import '../../stories/presentation/widgets/story_card.dart';
import '../data/profile_repository.dart';

/// Perfil propio (userId == null) o de otra persona.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.userId});
  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserIdProvider);
    final id = userId ?? me;
    if (id == null) return const SizedBox.shrink();
    final isMe = id == me;
    final profile = isMe ? ref.watch(myProfileProvider) : ref.watch(profileByIdProvider(id));
    final stories = ref.watch(authorStoriesProvider(id));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isMe ? 'Mi perfil' : 'Perfil'),
        actions: [
          if (isMe)
            IconButton(
              tooltip: 'Configuración',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            )
          else
            PopupMenuButton<String>(
              onSelected: (_) => showReportSheet(context, ref, targetType: 'profile', targetId: id),
              itemBuilder: (_) => [const PopupMenuItem(value: 'report', child: Text('Denunciar perfil'))],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(isMe ? myProfileProvider : profileByIdProvider(id));
          ref.invalidate(authorStoriesProvider(id));
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            profile.when(
              loading: () => const Padding(
                  padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
              error: (e, _) => ErrorView(error: e),
              data: (p) {
                if (p == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    AppAvatar(url: p.avatarUrl, alias: p.alias, radius: 48),
                    const SizedBox(height: 12),
                    Text('@${p.alias}',
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('En la comunidad desde ${DateFormat('MMMM y', 'es').format(p.createdAt)}',
                        style: theme.textTheme.bodySmall),
                    if (p.bio != null) ...[
                      const SizedBox(height: 12),
                      Text(p.bio!, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                    ],
                    if (isMe) ...[
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                        onPressed: () => context.push('/profile/edit'),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar perfil'),
                      ),
                    ],
                  ]),
                );
              },
            ),
            if (isMe) ...[
              ListTile(
                leading: const Icon(Icons.volunteer_activism_outlined),
                title: const Text('Historias que acompaño'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/activity?tab=1'),
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_border),
                title: const Text('Historias guardadas'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/activity?tab=0'),
              ),
              const Divider(),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(isMe ? 'Mis historias' : 'Historias publicadas',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            stories.when(
              loading: () => const Padding(
                  padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
              error: (e, _) => ErrorView(error: e),
              data: (list) => list.isEmpty
                  ? EmptyState(
                      icon: Icons.auto_stories_outlined,
                      title: isMe ? 'Todavía no publicaste historias' : 'Sin historias publicadas',
                    )
                  : Column(children: [for (final s in list) StoryCard(story: s)]),
            ),
          ],
        ),
      ),
    );
  }
}
