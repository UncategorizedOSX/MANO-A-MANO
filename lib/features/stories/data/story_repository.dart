import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_providers.dart';
import '../domain/story.dart';
import 'story_query.dart';

final storyRepositoryProvider =
    Provider((ref) => StoryRepository(ref.watch(supabaseProvider)));

class StoryRepository {
  StoryRepository(this._db);
  final SupabaseClient _db;

  static const pageSize = 15;
  static const _bucket = 'story-images';

  String get _uid => _db.auth.currentUser!.id;

  /// Feed paginado. El orden por defecto es cronológico: ninguna historia queda
  /// oculta por recibir poca interacción.
  Future<List<Story>> fetchFeed(StoryQuery query, {required int page}) async {
    var q = _db.from('stories_feed').select().inFilter('status', ['active', 'completed']);
    if (query.category != null) q = q.eq('category', query.category!.name);
    final term = query.search.trim().replaceAll(RegExp(r'[%,()*]'), ' ').trim();
    if (term.isNotEmpty) q = q.or('title.ilike.%$term%,body.ilike.%$term%');
    if (query.sort == StorySort.needsFunding) q = q.eq('needs_funding', true);

    final ordered = switch (query.sort) {
      StorySort.recent || StorySort.needsFunding => q.order('created_at', ascending: false),
      StorySort.mostAccompanied => q
          .order('supports_count', ascending: false)
          .order('created_at', ascending: false),
      StorySort.urgency => q
          .order('urgency_level', ascending: false)
          .order('created_at', ascending: false),
    };
    final from = page * pageSize;
    final rows = await ordered.order('id').range(from, from + pageSize - 1);
    return rows.map(Story.fromMap).toList();
  }

  /// Historias que la persona acompaña.
  Future<List<Story>> fetchSupported() async {
    final rows = await _db
        .from('supports')
        .select('story_id')
        .eq('user_id', _uid)
        .order('created_at', ascending: false);
    return _byIdsInOrder(rows.map((r) => r['story_id'] as String).toList());
  }

  Future<List<Story>> _byIdsInOrder(List<String> ids) async {
    if (ids.isEmpty) return [];
    final rows = await _db.from('stories_feed').select().inFilter('id', ids);
    final byId = {for (final r in rows) r['id'] as String: Story.fromMap(r)};
    return [for (final id in ids) if (byId[id] != null) byId[id]!];
  }

  Future<List<Story>> fetchByAuthor(String authorId) async {
    final rows = await _db
        .from('stories_feed')
        .select()
        .eq('author_id', authorId)
        .order('created_at', ascending: false);
    return rows.map(Story.fromMap).toList();
  }

  Future<List<Story>> fetchSaved() async {
    final rows = await _db
        .from('saved_stories')
        .select('story_id')
        .eq('user_id', _uid)
        .order('created_at', ascending: false);
    return _byIdsInOrder(rows.map((r) => r['story_id'] as String).toList());
  }

  Future<Story> fetchById(String id) async {
    final row = await _db.from('stories_feed').select().eq('id', id).single();
    return Story.fromMap(row);
  }

  Future<String> create(StoryDraft draft, {Uint8List? image, String? imageExt}) async {
    final data = {...draft.toMap(), 'author_id': _uid};
    if (image != null) data.addAll(await _uploadImage(image, imageExt ?? 'jpg'));
    final row = await _db.from('stories').insert(data).select('id').single();
    return row['id'] as String;
  }

  Future<void> update(
    Story original,
    StoryDraft draft, {
    Uint8List? newImage,
    String? imageExt,
    bool removeImage = false,
  }) async {
    final data = draft.toMap();
    if (newImage != null) {
      data.addAll(await _uploadImage(newImage, imageExt ?? 'jpg'));
    } else if (removeImage) {
      data['image_url'] = null;
      data['image_path'] = null;
    }
    await _db.from('stories').update(data).eq('id', original.id);
    if ((newImage != null || removeImage) && original.imagePath != null) {
      await _db.storage.from(_bucket).remove([original.imagePath!]);
    }
  }

  Future<void> setStatus(String storyId, StoryStatus status) =>
      _db.from('stories').update({'status': status.name}).eq('id', storyId);

  Future<void> delete(Story story) async {
    await _db.from('stories').delete().eq('id', story.id);
    if (story.imagePath != null) {
      await _db.storage.from(_bucket).remove([story.imagePath!]);
    }
  }

  Future<Map<String, String>> _uploadImage(Uint8List bytes, String ext) async {
    final clean = ext.toLowerCase().replaceAll('jpeg', 'jpg');
    final path = '$_uid/${DateTime.now().millisecondsSinceEpoch}.$clean';
    await _db.storage.from(_bucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: clean == 'png'
                ? 'image/png'
                : clean == 'webp'
                    ? 'image/webp'
                    : 'image/jpeg',
          ),
        );
    return {'image_path': path, 'image_url': _db.storage.from(_bucket).getPublicUrl(path)};
  }

  // ---- Interacciones ----

  Future<void> setSupported(String storyId, bool value) async {
    if (value) {
      await _db.from('supports').upsert({'story_id': storyId, 'user_id': _uid});
    } else {
      await _db.from('supports').delete().match({'story_id': storyId, 'user_id': _uid});
    }
  }

  Future<void> setSaved(String storyId, bool value) async {
    if (value) {
      await _db.from('saved_stories').upsert({'story_id': storyId, 'user_id': _uid});
    } else {
      await _db.from('saved_stories').delete().match({'story_id': storyId, 'user_id': _uid});
    }
  }

  // ---- Actualizaciones de la historia ----

  Future<List<StoryUpdate>> fetchUpdates(String storyId) async {
    final rows = await _db
        .from('story_updates')
        .select()
        .eq('story_id', storyId)
        .order('created_at', ascending: false);
    return rows.map(StoryUpdate.fromMap).toList();
  }

  Future<void> addUpdate(String storyId, String body, {UpdateKind kind = UpdateKind.novedad}) =>
      _db.from('story_updates').insert({
        'story_id': storyId,
        'author_id': _uid,
        'body': body.trim(),
        'kind': kind.name,
      });

  /// Marca la necesidad como resuelta y deja registrado el mensaje del autor.
  Future<void> markResolved(String storyId, String message) async {
    await addUpdate(storyId, message, kind: UpdateKind.resuelta);
    await setStatus(storyId, StoryStatus.completed);
  }

  Future<void> report({
    required String targetType,
    required String targetId,
    required String reason,
    String? details,
  }) =>
      _db.from('reports').upsert({
        'reporter_id': _uid,
        'target_type': targetType,
        'target_id': targetId,
        'reason': reason,
        'details': details,
      }, onConflict: 'reporter_id,target_type,target_id');
}
