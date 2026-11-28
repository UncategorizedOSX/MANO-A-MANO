import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../data/contribution_repository.dart';
import '../../../core/brand/illustration.dart';

/// Pantalla del autor: confirma los aportes que efectivamente recibió.
class ReviewContributionsScreen extends ConsumerWidget {
  const ReviewContributionsScreen({super.key, required this.storyId});
  final String storyId;

  Future<void> _review(BuildContext context, WidgetRef ref, Contribution c, ContributionStatus status) async {
    try {
      await ref.read(contributionRepositoryProvider).review(c.id, status);
      ref.invalidate(storyContributionsProvider(storyId));
      ref.invalidate(storyDetailProvider(storyId));
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(storyContributionsProvider(storyId));
    final story = ref.watch(storyDetailProvider(storyId)).value;
    final theme = Theme.of(context);
    final currency = story?.currency ?? 'ARS';

    return Scaffold(
      appBar: AppBar(title: const Text('Aportes recibidos')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(storyContributionsProvider(storyId).future),
        child: list.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(error: e),
          data: (items) => items.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 80),
                    EmptyState(
                      illustration: Illustration.brote,
                      title: 'Todavía no hay aportes registrados',
                      message: 'Cuando alguien registre un aporte vas a poder confirmarlo acá.',
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Confirmá sólo los aportes que realmente recibiste. '
                        'Así la comunidad confía en los montos que muestra tu historia.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    for (final c in items)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      formatMoney(c.amount, currency),
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _StatusBadge(status: c.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${c.contributorAlias != null ? '@${c.contributorAlias}' : 'Anónimo'} · '
                                '${DateFormat('dd/MM/yyyy HH:mm').format(c.createdAt.toLocal())}',
                                style: theme.textTheme.bodySmall,
                              ),
                              if (c.message != null) ...[
                                const SizedBox(height: 8),
                                Text('“${c.message}”', style: const TextStyle(fontStyle: FontStyle.italic)),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (c.status != ContributionStatus.confirmed)
                                    Expanded(
                                      child: FilledButton(
                                        style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                                        onPressed: () =>
                                            _review(context, ref, c, ContributionStatus.confirmed),
                                        child: const Text('Lo recibí'),
                                      ),
                                    ),
                                  if (c.status == ContributionStatus.pending) const SizedBox(width: 8),
                                  if (c.status != ContributionStatus.rejected)
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                                        onPressed: () =>
                                            _review(context, ref, c, ContributionStatus.rejected),
                                        child: const Text('No lo recibí'),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final ContributionStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      ContributionStatus.pending => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      ContributionStatus.confirmed => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      ContributionStatus.rejected => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status.label, style: TextStyle(color: fg, fontSize: 12)),
    );
  }
}
