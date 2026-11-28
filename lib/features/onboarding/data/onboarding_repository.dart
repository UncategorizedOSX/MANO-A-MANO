import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales no sensibles. Se inyecta en main() con override.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider debe sobreescribirse en main()'),
);

class WelcomeSeen extends Notifier<bool> {
  static const _key = 'welcome_seen_v1';

  @override
  bool build() => ref.watch(sharedPrefsProvider).getBool(_key) ?? false;

  Future<void> markSeen() async {
    state = true;
    await ref.read(sharedPrefsProvider).setBool(_key, true);
  }
}

final welcomeSeenProvider = NotifierProvider<WelcomeSeen, bool>(WelcomeSeen.new);
