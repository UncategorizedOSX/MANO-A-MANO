import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand/brand_mark.dart';
import '../../../core/brand/illustration.dart';
import '../../../core/motion/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../data/onboarding_repository.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _slides = [
    (
      Illustration.historia,
      'Una historia puede cambiar una vida',
      'Una comunidad solidaria donde podés contar lo que estás viviendo y encontrar personas '
          'dispuestas a darte una mano.',
    ),
    (
      Illustration.escribir,
      'Contá tu historia, sin trámites',
      'No pedimos documentos ni comprobantes. Contás con tus palabras qué necesitás y cómo te pueden ayudar.',
    ),
    (
      Illustration.brote,
      'Una mano puede hacer la diferencia',
      'Leé, acompañá, compartí y, si querés, colaborá. Siempre de forma voluntaria.',
    ),
  ];

  bool get _last => _page == _slides.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _go(String route) async {
    await ref.read(welcomeSeenProvider.notifier).markSeen();
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final medium = Motion.of(context, Motion.medium);

    return Scaffold(
      body: Stack(
        children: [
          // Forma orgánica beige de fondo, muy sutil.
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: MediaQuery.sizeOf(context).height * 0.58,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: const BorderRadius.vertical(bottom: Radius.elliptical(420, 140)),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                  child: Row(
                    children: [
                      const BrandWordmark(markSize: 26, fontSize: 15),
                      const Spacer(),
                      TextButton(onPressed: () => _go('/login'), child: const Text('Tengo cuenta con email')),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: medium,
                      switchInCurve: Motion.curve,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: child),
                      ),
                      child: IllustrationView(_slides[_page].$1, key: ValueKey(_page), height: 230),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) {
                      final (_, title, body) = _slides[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: AppTheme.display(context, size: 30),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              body,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: medium,
                        curve: Motion.curve,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? scheme.primary : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: AnimatedSize(
                    duration: medium,
                    curve: Motion.curve,
                    child: Column(
                      children: [
                        FilledButton(
                          onPressed: _last
                              ? () => _go('/alias')
                              : () => _pages.nextPage(
                                  duration: medium + const Duration(milliseconds: 60),
                                  curve: Motion.curve,
                                ),
                          child: Text(_last ? 'Elegir mi alias' : 'Siguiente'),
                        ),
                        if (_last) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Sin email, sin contraseña, sin trámites.',
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
