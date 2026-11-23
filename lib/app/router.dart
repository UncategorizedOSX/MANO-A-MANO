import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_providers.dart';
import '../features/activity/presentation/activity_screen.dart';
import '../features/onboarding/data/onboarding_repository.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/password_screens.dart';
import '../features/auth/presentation/alias_screen.dart';
import '../features/auth/presentation/protect_account_screen.dart';
import '../features/comments/presentation/comments_screen.dart';
import '../features/contributions/presentation/contribute_screen.dart';
import '../features/contributions/presentation/review_contributions_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/settings_screen.dart';
import '../features/stories/presentation/story_detail_screen.dart';
import '../features/stories/presentation/story_form_screen.dart';

/// Notifica al router cuando cambia la sesión.
class AuthRefresh extends ChangeNotifier {
  AuthRefresh(GoTrueClient auth) {
    _sub = auth.onAuthStateChange.listen((s) {
      if (s.event == AuthChangeEvent.passwordRecovery) recovering = true;
      if (s.event == AuthChangeEvent.signedOut) recovering = false;
      notifyListeners();
    });
  }
  late final StreamSubscription<AuthState> _sub;
  bool recovering = false;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

const _publicRoutes = {'/welcome', '/alias', '/login', '/forgot-password'};

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  final refresh = AuthRefresh(auth);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = auth.currentSession != null;
      final loc = state.matchedLocation;
      if (loc == '/splash') return null;
      if (refresh.recovering && loggedIn) {
        if (loc == '/reset-password') return null;
        refresh.recovering = false;
        return '/reset-password';
      }
      if (!loggedIn) {
        if (_publicRoutes.contains(loc)) return null;
        return ref.read(welcomeSeenProvider) ? '/alias' : '/welcome';
      }
      if (_publicRoutes.contains(loc)) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashGate()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/', builder: (_, _) => const HomeShell()),
      GoRoute(
        path: '/activity',
        builder: (_, s) => ActivityScreen(initialTab: s.uri.queryParameters['tab'] == '1' ? 1 : 0),
      ),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/alias', builder: (_, _) => const AliasScreen()),
      GoRoute(path: '/protect-account', builder: (_, _) => const ProtectAccountScreen()),
      GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: '/reset-password', builder: (_, _) => const ResetPasswordScreen()),
      GoRoute(path: '/create', builder: (_, _) => const StoryFormScreen()),
      GoRoute(
        path: '/story/:id',
        builder: (_, s) => StoryDetailScreen(
          storyId: s.pathParameters['id']!,
          heroTag: s.extra is String ? s.extra! as String : null,
        ),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) => StoryFormScreen(storyId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'comments',
            builder: (_, s) => CommentsScreen(storyId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'contribute',
            builder: (_, s) => ContributeScreen(storyId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'contributions',
            builder: (_, s) => ReviewContributionsScreen(storyId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/user/:id',
        builder: (_, s) => ProfileScreen(userId: s.pathParameters['id']!),
      ),
      GoRoute(path: '/profile/edit', builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    ],
  );
});

/// Muestra la marca un instante y deja que el router decida el destino.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) context.go('/');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SplashScreen();
}
