import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase_providers.dart';

final authRepositoryProvider =
    Provider((ref) => AuthRepository(ref.watch(supabaseProvider)));

class AuthRepository {
  AuthRepository(this._db);
  final SupabaseClient _db;

  Future<bool> isAliasAvailable(String alias) async {
    final res = await _db.rpc('is_alias_available', params: {'p_alias': alias.trim()});
    return res as bool;
  }

  /// Devuelve true si la cuenta quedó con sesión iniciada; false si hace falta
  /// confirmar el email primero.
  Future<bool> signUp({
    required String email,
    required String password,
    required String alias,
    required DateTime birthDate,
  }) async {
    final res = await _db.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: Env.authRedirectUrl,
      data: {
        'alias': alias.trim(),
        'birth_date': DateFormat('yyyy-MM-dd').format(birthDate),
      },
    );
    return res.session != null;
  }

  Future<void> signIn(String email, String password) =>
      _db.auth.signInWithPassword(email: email.trim(), password: password);

  Future<void> signOut() => _db.auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _db.auth.resetPasswordForEmail(email.trim(), redirectTo: Env.authRedirectUrl);

  Future<void> updatePassword(String newPassword) =>
      _db.auth.updateUser(UserAttributes(password: newPassword));
}
