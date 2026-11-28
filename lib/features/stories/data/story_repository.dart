import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/media/image_processing.dart';
import '../../../core/supabase_providers.dart';
import '../domain/story.dart';
import 'story_query.dart';

final storyRepositoryProvider = Provider((ref) => StoryRepository(ref.watch(supabaseProvider)));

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
      StorySort.mostAccompanied =>
        q.order('supports_count', ascending: false).order('created_at', ascending: false),
      StorySort.urgency => q.order('urgency_level', ascending: false).order('created_at', ascending: false),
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
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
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

  Future<String> create(StoryDraft draft, {ProcessedImage? image}) async {
    final data = {...draft.toMap(), 'author_id': _uid};
    if (image != null) data.addAll(await _uploadImage(image));
    try {
      final row = await _db.from('stories').insert(data).select('id').single();
      return row['id'] as String;
    } catch (_) {
      // Si la historia no se guarda, no dejamos fotos huérfanas en Storage.
      await _removeQuietly([data['image_path'], data['image_thumb_path']]);
      rethrow;
    }
  }

  Future<void> update(
    Story original,
    StoryDraft draft, {
    ProcessedImage? newImage,
    bool removeImage = false,
  }) async {
    final data = draft.toMap();
    if (newImage != null) {
      data.addAll(await _uploadImage(newImage));
    } else if (removeImage) {
      data.addAll({
        'image_url': null,
        'image_path': null,
        'image_thumb_url': null,
        'image_thumb_path': null,
        'image_blurhash': null,
        'image_aspect': null,
      });
    }
    try {
      await _db.from('stories').update(data).eq('id', original.id);
    } catch (_) {
      if (newImage != null) await _removeQuietly([data['image_path'], data['image_thumb_path']]);
      rethrow;
    }
    if ((newImage != null || removeImage) && original.storagePaths.isNotEmpty) {
      await _db.storage.from(_bucket).remove(original.storagePaths);
    }
  }

  Future<void> setStatus(String storyId, StoryStatus status) =>
      _db.from('stories').update({'status': status.name}).eq('id', storyId);

  Future<void> delete(Story story) async {
    await _db.from('stories').delete().eq('id', story.id);
    if (story.storagePaths.isNotEmpty) {
      await _db.storage.from(_bucket).remove(story.storagePaths);
    }
  }

  Future<void> _removeQuietly(List<Object?> paths) async {
    final list = paths.whereType<String>().toList();
    if (list.isEmpty) return;
    try {
      await _db.storage.from(_bucket).remove(list);
    } catch (_) {
      // La limpieza es de mejor esfuerzo: no ocultamos el error original.
    }
  }

  /// Sube la versión de detalle y la miniatura (ya procesadas en el teléfono).
  Future<Map<String, Object>> _uploadImage(ProcessedImage image) async {
    final base = '$_uid/${DateTime.now().millisecondsSinceEpoch}';
    final fullPath = '$base.jpg';
    final thumbPath = '${base}_t.jpg';
    final storage = _db.storage.from(_bucket);
    const opts = FileOptions(contentType: 'image/jpeg', cacheControl: '31536000');
    await storage.uploadBinary(fullPath, image.full, fileOptions: opts);
    try {
      await storage.uploadBinary(thumbPath, image.thumb, fileOptions: opts);
    } catch (_) {
      await storage.remove([fullPath]);
      rethrow;
    }
    return {
      'image_path': fullPath,
      'image_url': storage.getPublicUrl(fullPath),
      'image_thumb_path': thumbPath,
      'image_thumb_url': storage.getPublicUrl(thumbPath),
      'image_blurhash': image.blurHash,
      'image_aspect': image.aspectRatio,
    };
  }

  // ---- Interacciones ----

  Future<void> setSupported(String storyId, bool value) async {
    if (value) {
      await _db.from('supports').upsert({'story_id': storyId, 'user_id': _uid}, ignoreDuplicates: true);
    } else {
      await _db.from('supports').delete().match({'story_id': storyId, 'user_id': _uid});
    }
  }

  Future<void> setSaved(String storyId, bool value) async {
    if (value) {
      await _db.from('saved_stories').upsert({'story_id': storyId, 'user_id': _uid}, ignoreDuplicates: true);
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

  Future<void> addUpdate(String storyId, String body, {UpdateKind kind = UpdateKind.novedad}) => _db
      .from('story_updates')
      .insert({'story_id': storyId, 'author_id': _uid, 'body': body.trim(), 'kind': kind.name});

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
  }) => _db
      .from('reports')
      .upsert(
        {
          'reporter_id': _uid,
          'target_type': targetType,
          'target_id': targetId,
          'reason': reason,
          'details': details,
        },
        onConflict: 'reporter_id,target_type,target_id',
        ignoreDuplicates: true,
      );
}
