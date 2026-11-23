import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_providers.dart';

enum ContributionStatus {
  pending('Pendiente de confirmación'),
  confirmed('Confirmado'),
  rejected('No recibido');

  const ContributionStatus(this.label);
  final String label;
}

class Contribution {
  const Contribution({
    required this.id,
    required this.storyId,
    this.contributorId,
    this.contributorAlias,
    required this.amount,
    this.message,
    required this.isAnonymous,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String storyId;
  final String? contributorId;
  final String? contributorAlias;
  final double amount;
  final String? message;
  final bool isAnonymous;
  final ContributionStatus status;
  final DateTime createdAt;

  factory Contribution.fromMap(Map<String, dynamic> m) => Contribution(
        id: m['id'] as String,
        storyId: m['story_id'] as String,
        contributorId: m['contributor_id'] as String?,
        contributorAlias: m['contributor_alias'] as String?,
        amount: (m['amount'] as num).toDouble(),
        message: m['message'] as String?,
        isAnonymous: m['is_anonymous'] as bool,
        status: ContributionStatus.values.byName(m['status'] as String),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

final contributionRepositoryProvider =
    Provider((ref) => ContributionRepository(ref.watch(supabaseProvider)));

/// Aportes de una historia (RLS: el autor ve todos; quien colaboró, los suyos).
final storyContributionsProvider =
    FutureProvider.autoDispose.family<List<Contribution>, String>((ref, storyId) {
  return ref.watch(contributionRepositoryProvider).fetchForStory(storyId);
});

class ContributionRepository {
  ContributionRepository(this._db);
  final SupabaseClient _db;

  Future<List<Contribution>> fetchForStory(String storyId) async {
    final rows = await _db
        .from('contributions_with_alias')
        .select()
        .eq('story_id', storyId)
        .order('created_at', ascending: false);
    return rows.map(Contribution.fromMap).toList();
  }

  Future<void> register({
    required String storyId,
    required double amount,
    String? message,
    required bool anonymous,
  }) =>
      _db.from('contributions').insert({
        'story_id': storyId,
        'contributor_id': _db.auth.currentUser!.id,
        'amount': amount,
        'message': (message?.trim().isEmpty ?? true) ? null : message!.trim(),
        'is_anonymous': anonymous,
      });

  Future<void> review(String contributionId, ContributionStatus status) => _db
      .from('contributions')
      .update({'status': status.name}).eq('id', contributionId);
}
