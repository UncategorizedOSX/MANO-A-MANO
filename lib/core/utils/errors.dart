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
    if (m.contains('anonymous sign-ins are disabled')) {
      return 'El acceso con alias todavía no está habilitado en el servidor '
          '(Supabase → Authentication → "Allow anonymous sign-ins").';
    }
    if (m.contains('database error saving new user')) {
      return 'No pudimos crear tu cuenta. Probá con otro alias; si sigue pasando, '
          'el servidor no está configurado por completo.';
    }
    if (m.contains('rate limit')) return 'Demasiados intentos seguidos. Esperá unos minutos.';
    return error.message;
  }
  if (error is PostgrestException) {
    if (error.code == '23505') return 'Ese valor ya está en uso.';
    if (error.code == 'P0001') return error.message;
    // Función o tabla inexistente: faltan las migraciones de la base de datos.
    if (error.code == 'PGRST202' ||
        error.code == 'PGRST205' ||
        error.code == '42P01' ||
        error.code == '42883') {
      return 'El servidor todavía no está configurado (faltan las migraciones de la base de datos).';
    }
    if (error.code == '42501') {
      return 'El servidor no tiene los permisos configurados (código 42501).';
    }
    return 'Error del servidor (código ${error.code ?? '?'}). Intentá de nuevo.';
  }
  if (error is StorageException) return 'No se pudo subir la imagen: ${error.message}';
  final s = error.toString();
  if (s.contains('SocketException') || s.contains('ClientException')) {
    return 'Sin conexión. Revisá tu internet.';
  }
  return 'Algo salió mal. Intentá de nuevo.';
}
