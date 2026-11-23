import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/supabase_providers.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(supabaseProvider)));

class AuthRepository {
  AuthRepository(this._db);
  final SupabaseClient _db;

  User? get currentUser => _db.auth.currentUser;

  /// true si la cuenta todavía no tiene email (vive sólo en este teléfono).
  bool get isAnonymous => _db.auth.currentUser?.isAnonymous ?? false;

  Future<bool> isAliasAvailable(String alias) async {
    final res = await _db.rpc('is_alias_available', params: {'p_alias': alias.trim()});
    return res as bool;
  }

  /// Entrada principal: sólo alias + declaración de mayoría de edad.
  /// Crea una cuenta anónima real en Supabase Auth (sin email ni contraseña).
  Future<void> enterWithAlias(String alias) =>
      _db.auth.signInAnonymously(data: {'alias': alias.trim(), 'adult_confirmed': true});

  /// Cuentas que ya protegieron su acceso con email.
  Future<void> signIn(String email, String password) =>
      _db.auth.signInWithPassword(email: email.trim(), password: password);

  Future<void> signOut() => _db.auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _db.auth.resetPasswordForEmail(email.trim(), redirectTo: Env.authRedirectUrl);

  Future<void> updatePassword(String newPassword) =>
      _db.auth.updateUser(UserAttributes(password: newPassword));

  /// Paso 1 para proteger una cuenta anónima: vincular un email (llega un enlace).
  Future<void> linkEmail(String email) =>
      _db.auth.updateUser(UserAttributes(email: email.trim()), emailRedirectTo: Env.authRedirectUrl);

  /// true cuando el email vinculado ya fue confirmado (falta la contraseña).
  bool get hasConfirmedEmail => currentUser?.emailConfirmedAt != null && currentUser?.email != null;

  Future<void> refreshUser() async {
    if (_db.auth.currentSession != null) await _db.auth.refreshSession();
  }
}
