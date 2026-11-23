/// Configuración inyectada en tiempo de compilación con --dart-define.
///
/// flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///             --dart-define=SUPABASE_KEY=sb_publishable_...
/// (SUPABASE_KEY es la clave publicable; la clave "anon" legacy también funciona.)
class Env {
  Env._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  /// Esquema de deep link para confirmación de email y recuperar contraseña.
  /// Debe coincidir con AndroidManifest.xml y con las "Redirect URLs" de Supabase.
  static const authRedirectUrl = 'app.manoamano://auth-callback';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}

/// URL pública opcional para compartir historias (ej. https://manoamano.app/h).
/// Si no está configurada se comparte sólo el texto.
const shareBaseUrl = String.fromEnvironment('SHARE_BASE_URL');
