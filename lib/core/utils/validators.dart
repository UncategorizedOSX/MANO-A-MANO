class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _alias = RegExp(r'^[A-Za-z0-9_.áéíóúÁÉÍÓÚñÑ]{3,30}$');

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Ingresá tu email';
    if (!_email.hasMatch(v.trim())) return 'Email inválido';
    return null;
  }

  /// Mínimo 8 caracteres, con al menos una letra y un número.
  static String? password(String? v) {
    if (v == null || v.length < 8) return 'Mínimo 8 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Incluí al menos una letra y un número';
    }
    return null;
  }

  static String? alias(String? v) {
    if (v == null || v.trim().isEmpty) return 'Elegí un alias';
    if (!_alias.hasMatch(v.trim())) {
      return '3 a 30 caracteres: letras, números, punto o guion bajo';
    }
    return null;
  }

  static String? lengthBetween(String? v, int min, int max, String field) {
    final len = v?.trim().length ?? 0;
    if (len < min) return '$field: mínimo $min caracteres';
    if (len > max) return '$field: máximo $max caracteres';
    return null;
  }

  static bool isAdult(DateTime birthDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final eighteen = DateTime(birthDate.year + 18, birthDate.month, birthDate.day);
    return !eighteen.isAfter(DateTime(today.year, today.month, today.day));
  }
}
