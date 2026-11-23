import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_providers.dart';

class Comment {
  const Comment({
    required this.id,
    required this.storyId,
    required this.authorId,
    required this.authorAlias,
    this.authorAvatarUrl,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String storyId;
  final String authorId;
  final String authorAlias;
  final String? authorAvatarUrl;
  final String body;
  final DateTime createdAt;

  factory Comment.fromMap(Map<String, dynamic> m) => Comment(
        id: m['id'] as String,
        storyId: m['story_id'] as String,
        authorId: m['author_id'] as String,
        authorAlias: (m['author_alias'] as String?) ?? 'Usuario',
        authorAvatarUrl: m['author_avatar_url'] as String?,
        body: m['body'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

final commentRepositoryProvider =
    Provider((ref) => CommentRepository(ref.watch(supabaseProvider)));

final commentsProvider =
    FutureProvider.autoDispose.family<List<Comment>, String>((ref, storyId) {
  return ref.watch(commentRepositoryProvider).fetch(storyId);
});

class CommentRepository {
  CommentRepository(this._db);
  final SupabaseClient _db;

  Future<List<Comment>> fetch(String storyId) async {
    final rows = await _db
        .from('comments_with_author')
        .select()
        .eq('story_id', storyId)
        .order('created_at')
        .limit(500);
    return rows.map(Comment.fromMap).toList();
  }

  Future<void> add(String storyId, String body) => _db.from('comments').insert({
        'story_id': storyId,
        'author_id': _db.auth.currentUser!.id,
        'body': body.trim(),
      });

  Future<void> delete(String commentId) =>
      _db.from('comments').delete().eq('id', commentId);
}
