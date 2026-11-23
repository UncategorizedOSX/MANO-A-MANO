import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../data/profile_repository.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _alias = TextEditingController();
  final _bio = TextEditingController();
  Uint8List? _avatar;
  String? _avatarExt;
  bool _saving = false;
  Profile? _profile;

  @override
  void dispose() {
    _alias.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 85);
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (bytes.lengthInBytes > 2 * 1024 * 1024) {
      if (mounted) showSnack(context, 'La imagen supera 2 MB.');
      return;
    }
    setState(() {
      _avatar = bytes;
      _avatarExt = f.name.split('.').last;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).update(
            current: _profile!,
            alias: _alias.text,
            bio: _bio.text,
            avatar: _avatar,
            avatarExt: _avatarExt,
          );
      ref.invalidate(myProfileProvider);
      ref.invalidate(feedProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(myProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e),
        data: (p) {
          if (p == null) return const SizedBox.shrink();
          if (_profile == null) {
            _profile = p;
            _alias.text = p.alias;
            _bio.text = p.bio ?? '';
          }
          final nextChange = p.nextAliasChange;
          return Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(24), children: [
              Center(
                child: GestureDetector(
                  onTap: _pick,
                  child: Stack(children: [
                    _avatar != null
                        ? CircleAvatar(radius: 52, backgroundImage: MemoryImage(_avatar!))
                        : AppAvatar(url: p.avatarUrl, alias: p.alias, radius: 52),
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(radius: 18, child: Icon(Icons.camera_alt_outlined, size: 18)),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _alias,
                enabled: nextChange == null,
                maxLength: 30,
                decoration: InputDecoration(
                  labelText: 'Alias',
                  prefixText: '@',
                  helperText: nextChange == null
                      ? 'Podés cambiarlo una vez cada 30 días'
                      : 'Podrás cambiarlo desde el ${DateFormat('dd/MM/yyyy').format(nextChange)}',
                ),
                validator: Validators.alias,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bio,
                maxLength: 500,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Biografía (opcional)'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Guardar'),
              ),
            ]),
          );
        },
      ),
    );
  }
}
