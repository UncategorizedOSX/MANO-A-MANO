import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand/illustration.dart';
import '../../../core/supabase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../data/auth_repository.dart';

/// Opcional: vincular email y contraseña a una cuenta creada sólo con alias,
/// para no perderla al cambiar de teléfono.
class ProtectAccountScreen extends ConsumerStatefulWidget {
  const ProtectAccountScreen({super.key});

  @override
  ConsumerState<ProtectAccountScreen> createState() => _ProtectAccountScreenState();
}

class _ProtectAccountScreenState extends ConsumerState<ProtectAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _loading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(authStateProvider); // se reconstruye cuando se confirma el email
    final repo = ref.read(authRepositoryProvider);
    final theme = Theme.of(context);
    final confirmed = repo.hasConfirmedEmail;

    return Scaffold(
      appBar: AppBar(title: const Text('Proteger mi cuenta')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: IllustrationView(Illustration.guardadas, height: 120)),
              const SizedBox(height: 12),
              Text(
                confirmed ? 'Último paso: elegí una contraseña' : 'No pierdas tu cuenta',
                textAlign: TextAlign.center,
                style: AppTheme.display(context, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                confirmed
                    ? 'Con tu email y esta contraseña vas a poder entrar desde cualquier teléfono.'
                    : 'Vinculá un email para recuperar tu cuenta si cambiás de celular. '
                          'Es opcional y nunca se muestra en la comunidad.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              if (!confirmed && !_emailSent) ...[
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading
                      ? null
                      : () => _run(() async {
                          await repo.linkEmail(_email.text);
                          if (mounted) setState(() => _emailSent = true);
                        }),
                  child: const Text('Enviar enlace de confirmación'),
                ),
              ] else if (!confirmed) ...[
                EmptyState(
                  illustration: Illustration.historia,
                  title: 'Revisá tu email',
                  message:
                      'Abrí el enlace que te enviamos desde este teléfono. '
                      'Después volvé acá para elegir tu contraseña.',
                  action: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(200, 48)),
                    onPressed: _loading
                        ? null
                        : () async {
                            setState(() => _loading = true);
                            try {
                              await repo.refreshUser();
                            } catch (e) {
                              if (context.mounted) showSnack(context, friendlyError(e));
                            } finally {
                              if (mounted) setState(() => _loading = false);
                            }
                          },
                    child: const Text('Ya lo confirmé'),
                  ),
                ),
              ] else ...[
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    helperText: 'Mínimo 8 caracteres, con letras y números',
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password2,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Repetir contraseña'),
                  validator: (v) => v != _password.text ? 'Las contraseñas no coinciden' : null,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading
                      ? null
                      : () => _run(() async {
                          await repo.updatePassword(_password.text);
                          if (!context.mounted) return;
                          showSnack(context, 'Listo: tu cuenta está protegida.');
                          context.pop();
                        }),
                  child: const Text('Guardar contraseña'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
