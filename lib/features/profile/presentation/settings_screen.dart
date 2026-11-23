import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/supabase_providers.dart';
import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/auth_repository.dart';
import '../data/profile_repository.dart';
import '../../../core/theme/app_icons.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  Future<void> _toggle(Profile p, {bool? allowComments}) async {
    try {
      await ref.read(profileRepositoryProvider).update(current: p, allowComments: allowComments);
      ref.invalidate(myProfileProvider);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _signOut() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo.isAnonymous) {
      final ok = await confirmDialog(
        context,
        title: '¿Cerrar sesión?',
        message:
            'Tu cuenta no tiene email: si cerrás sesión no vas a poder volver a entrar '
            'con este alias. Te recomendamos protegerla primero.',
        confirm: 'Cerrar sesión igual',
        destructive: true,
      );
      if (!ok) return;
    }
    await repo.signOut();
  }

  Future<void> _deleteAccount() async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar cuenta',
      message:
          'Se eliminarán de forma permanente tu perfil, tus historias, comentarios, '
          'imágenes y registros de aportes. Esta acción no se puede deshacer.',
      confirm: 'Eliminar definitivamente',
      destructive: true,
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref.read(profileRepositoryProvider).deleteAccount();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(myProfileProvider).value;
    final user = ref.watch(supabaseProvider).auth.currentUser;
    final email = user?.email;
    final anonymous = user?.isAnonymous ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          children: [
            if (anonymous)
              Card(
                color: Theme.of(context).colorScheme.surfaceContainer,
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                  leading: const Icon(AppIcons.privacy),
                  title: const Text(
                    'Tu cuenta está sólo en este teléfono',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Protegela con un email para no perderla si cambiás de celular.'),
                  trailing: const Icon(AppIcons.chevronRight),
                  onTap: () => context.push('/protect-account'),
                ),
              )
            else
              ListTile(
                leading: const Icon(AppIcons.email),
                title: const Text('Email de la cuenta'),
                subtitle: Text('${email ?? ''}\nPrivado: nadie más lo ve'),
                isThreeLine: true,
              ),
            const Divider(),
            const ListTile(dense: true, title: Text('PRIVACIDAD')),
            if (profile != null) ...[
              SwitchListTile(
                secondary: const Icon(AppIcons.comment),
                title: const Text('Permitir comentarios en mis historias'),
                value: profile.allowComments,
                onChanged: (v) => _toggle(profile, allowComments: v),
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(AppIcons.logout),
              title: const Text('Cerrar sesión'),
              onTap: _signOut,
            ),
            ListTile(
              leading: Icon(AppIcons.deleteForever, color: Theme.of(context).colorScheme.error),
              title: Text('Eliminar cuenta', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: _deleteAccount,
            ),
            const SizedBox(height: 24),
            const Center(child: Text('MANO A MANO · v1.0.0')),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
