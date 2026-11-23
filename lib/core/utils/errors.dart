import 'package:supabase_flutter/supabase_flutter.dart';

/// Traduce errores técnicos a mensajes comprensibles.
String friendlyError(Object error) {
  if (error is AuthException) {
    final m = error.message.toLowerCase();
    if (m.contains('invalid login')) return 'Email o contraseña incorrectos.';
    if (m.contains('email not confirmed')) {
      return 'Confirmá tu email antes de ingresar. Revisá tu bandeja de entrada.';
    }
    if (m.contains('already registered')) return 'Ese email ya tiene una cuenta.';
    if (m.contains('mayor de 18')) return 'Tenés que ser mayor de 18 años.';
    if (m.contains('database error saving new user')) {
      return 'No pudimos crear la cuenta. Probá con otro alias.';
    }
    return error.message;
  }
  if (error is PostgrestException) {
    if (error.code == '23505') return 'Ese valor ya está en uso.';
    if (error.code == 'P0001') return error.message;
    return 'Error del servidor. Intentá de nuevo.';
  }
  if (error is StorageException) return 'No se pudo subir la imagen: ${error.message}';
  final s = error.toString();
  if (s.contains('SocketException') || s.contains('ClientException')) {
    return 'Sin conexión. Revisá tu internet.';
  }
  return 'Algo salió mal. Intentá de nuevo.';
}
