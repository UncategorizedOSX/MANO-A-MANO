import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_providers.dart';

class Profile {
  const Profile({
    required this.id,
    required this.alias,
    this.avatarUrl,
    this.avatarPath,
    this.bio,
    required this.showLocation,
    required this.allowComments,
    this.aliasChangedAt,
    required this.createdAt,
  });

  final String id;
  final String alias;
  final String? avatarUrl;
  final String? avatarPath;
  final String? bio;
  final bool showLocation;
  final bool allowComments;
  final DateTime? aliasChangedAt;
  final DateTime createdAt;

  /// Próxima fecha en la que puede cambiar el alias (null = ahora).
  DateTime? get nextAliasChange {
    if (aliasChangedAt == null) return null;
    final next = aliasChangedAt!.add(const Duration(days: 30));
    return next.isAfter(DateTime.now()) ? next : null;
  }

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        alias: m['alias'] as String,
        avatarUrl: m['avatar_url'] as String?,
        avatarPath: m['avatar_path'] as String?,
        bio: m['bio'] as String?,
        showLocation: (m['show_location'] as bool?) ?? true,
        allowComments: (m['allow_comments'] as bool?) ?? true,
        aliasChangedAt: m['alias_changed_at'] == null
            ? null
            : DateTime.parse(m['alias_changed_at'] as String),
        createdAt: DateTime.parse(m['created_at'] as String),
      );
}

final profileRepositoryProvider =
    Provider((ref) => ProfileRepository(ref.watch(supabaseProvider)));

final myProfileProvider = FutureProvider<Profile?>((ref) async {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  return ref.watch(profileRepositoryProvider).fetch(uid);
});

final profileByIdProvider =
    FutureProvider.autoDispose.family<Profile, String>((ref, id) {
  return ref.watch(profileRepositoryProvider).fetch(id);
});

class ProfileRepository {
  ProfileRepository(this._db);
  final SupabaseClient _db;
  static const _bucket = 'avatars';

  String get _uid => _db.auth.currentUser!.id;

  Future<Profile> fetch(String id) async {
    final row = await _db
        .from('profiles')
        .select('id, alias, avatar_url, avatar_path, bio, show_location, '
            'allow_comments, alias_changed_at, created_at')
        .eq('id', id)
        .single();
    return Profile.fromMap(row);
  }

  Future<void> update({
    required Profile current,
    String? alias,
    String? bio,
    bool? showLocation,
    bool? allowComments,
    Uint8List? avatar,
    String? avatarExt,
  }) async {
    final data = <String, dynamic>{};
    if (alias != null && alias.trim() != current.alias) data['alias'] = alias.trim();
    if (bio != null) data['bio'] = bio.trim().isEmpty ? null : bio.trim();
    if (showLocation != null) data['show_location'] = showLocation;
    if (allowComments != null) data['allow_comments'] = allowComments;

    String? oldAvatar;
    if (avatar != null) {
      final ext = (avatarExt ?? 'jpg').toLowerCase().replaceAll('jpeg', 'jpg');
      final path = '$_uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
      await _db.storage.from(_bucket).uploadBinary(
            path,
            avatar,
            fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg'),
          );
      data['avatar_path'] = path;
      data['avatar_url'] = _db.storage.from(_bucket).getPublicUrl(path);
      oldAvatar = current.avatarPath;
    }
    if (data.isEmpty) return;
    await _db.from('profiles').update(data).eq('id', _uid);
    if (oldAvatar != null) await _db.storage.from(_bucket).remove([oldAvatar]);
  }

  /// Borra los archivos del usuario y luego la cuenta (cascada en la base).
  Future<void> deleteAccount() async {
    for (final bucket in ['avatars', 'story-images']) {
      final files = await _db.storage.from(bucket).list(path: _uid);
      if (files.isNotEmpty) {
        await _db.storage.from(bucket).remove([for (final f in files) '$_uid/${f.name}']);
      }
    }
    await _db.rpc('delete_my_account');
    await _db.auth.signOut();
  }
}
