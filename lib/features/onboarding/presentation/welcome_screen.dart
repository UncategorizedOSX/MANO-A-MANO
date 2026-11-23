import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      Icons.handshake_outlined,
      'Una historia puede cambiar una vida',
      'MANO A MANO es una comunidad solidaria donde podés contar lo que estás viviendo '
          'y encontrar personas dispuestas a darte una mano.'
    ),
    (
      Icons.edit_note,
      'Contá tu historia, sin trámites',
      'No pedimos documentos ni comprobantes. Contás con tus palabras qué necesitás '
          'y cómo te pueden ayudar.'
    ),
    (
      Icons.volunteer_activism_outlined,
      'Acompañá a otras personas',
      'Leé, acompañá, compartí y, si querés, colaborá. Siempre de forma voluntaria.'
    ),
  ];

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
    final last = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: () => _go('/login'), child: const Text('Ya tengo cuenta')),
          ),
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final (icon, title, body) in _slides)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(color: scheme.secondaryContainer, shape: BoxShape.circle),
                        child: Icon(icon, size: 72, color: scheme.primary),
                      ),
                      const SizedBox(height: 36),
                      Text(title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 16),
                      Text(body,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5)),
                    ]),
                  ),
              ],
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.all(4),
                width: i == _page ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page ? scheme.primary : scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: FilledButton(
              onPressed: last
                  ? () => _go('/register')
                  : () => _pages.nextPage(
                      duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
              child: Text(last ? 'Crear mi cuenta' : 'Siguiente'),
            ),
          ),
        ]),
      ),
    );
  }
}
