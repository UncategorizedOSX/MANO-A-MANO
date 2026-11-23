import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/supabase_providers.dart';
import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../../auth/data/auth_repository.dart';
import '../data/profile_repository.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  Future<void> _toggle(Profile p, {bool? showLocation, bool? allowComments}) async {
    try {
      await ref.read(profileRepositoryProvider).update(
            current: p, showLocation: showLocation, allowComments: allowComments);
      ref.invalidate(myProfileProvider);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    }
  }

  Future<void> _deleteAccount() async {
    final ok = await confirmDialog(
      context,
      title: 'Eliminar cuenta',
      message: 'Se eliminarán de forma permanente tu perfil, tus historias, comentarios, '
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
    final email = ref.watch(supabaseProvider).auth.currentUser?.email;
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(children: [
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Email de la cuenta'),
            subtitle: Text('${email ?? ''}\nPrivado: nadie más lo ve'),
            isThreeLine: true,
          ),
          const Divider(),
          const ListTile(dense: true, title: Text('PRIVACIDAD')),
          if (profile != null) ...[
            SwitchListTile(
              secondary: const Icon(Icons.place_outlined),
              title: const Text('Mostrar ubicación en mis historias'),
              value: profile.showLocation,
              onChanged: (v) => _toggle(profile, showLocation: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.chat_bubble_outline),
              title: const Text('Permitir comentarios en mis historias'),
              value: profile.allowComments,
              onChanged: (v) => _toggle(profile, allowComments: v),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
            title: Text('Eliminar cuenta',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
            onTap: _deleteAccount,
          ),
          const SizedBox(height: 24),
          const Center(child: Text('MANO A MANO · v1.0.0')),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
