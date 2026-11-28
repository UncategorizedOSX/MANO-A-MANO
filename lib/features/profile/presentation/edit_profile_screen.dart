import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/media/image_processing.dart';
import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../../stories/data/story_providers.dart';
import '../data/profile_repository.dart';
import '../../../core/theme/app_icons.dart';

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
  bool _processing = false;
  bool _saving = false;
  Profile? _profile;

  @override
  void dispose() {
    _alias.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 92);
    if (f == null) return;
    setState(() => _processing = true);
    try {
      final processed = await processAvatar(await f.readAsBytes());
      if (mounted) setState(() => _avatar = processed);
    } catch (e) {
      if (mounted) showSnack(context, e is ImageProcessingException ? e.message : friendlyError(e));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .update(current: _profile!, alias: _alias.text, bio: _bio.text, avatar: _avatar);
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
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: GestureDetector(
                    onTap: _pick,
                    child: Stack(
                      children: [
                        _avatar != null
                            ? CircleAvatar(radius: 52, backgroundImage: MemoryImage(_avatar!))
                            : AppAvatar(url: p.avatarUrl, alias: p.alias, radius: 52),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(radius: 18, child: Icon(AppIcons.camera, size: 18)),
                        ),
                      ],
                    ),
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
                  onPressed: _saving || _processing ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Text('Guardar'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
