import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';

/// Crear (storyId == null) o editar una historia.
class StoryFormScreen extends ConsumerStatefulWidget {
  const StoryFormScreen({super.key, this.storyId});
  final String? storyId;

  @override
  ConsumerState<StoryFormScreen> createState() => _StoryFormScreenState();
}

class _StoryFormScreenState extends ConsumerState<StoryFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _location = TextEditingController();
  final _goal = TextEditingController();
  final _paymentInfo = TextEditingController();
  StoryCategory? _category;
  PaymentMethod _payment = PaymentMethod.none;
  Uint8List? _image;
  String? _imageExt;
  bool _removeImage = false;
  bool _saving = false;
  Story? _original;
  bool _loaded = false;

  bool get _isEdit => widget.storyId != null;

  @override
  void dispose() {
    for (final c in [_title, _body, _location, _goal, _paymentInfo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Story s) {
    _original = s;
    _title.text = s.title;
    _body.text = s.body;
    _location.text = s.location ?? '';
    _goal.text = s.goalAmount?.toStringAsFixed(0) ?? '';
    _paymentInfo.text = s.paymentInfo ?? '';
    _category = s.category;
    _payment = s.paymentMethod;
    _loaded = true;
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 82);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > 5 * 1024 * 1024) {
      if (mounted) showSnack(context, 'La imagen supera 5 MB.');
      return;
    }
    setState(() {
      _image = bytes;
      _imageExt = file.name.split('.').last;
      _removeImage = false;
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_category == null) {
      showSnack(context, 'Elegí una categoría');
      return;
    }
    setState(() => _saving = true);
    final draft = StoryDraft(
      title: _title.text,
      body: _body.text,
      category: _category!,
      location: _location.text,
      goalAmount: double.tryParse(_goal.text.replaceAll('.', '').replaceAll(',', '.')),
      paymentMethod: _payment,
      paymentInfo: _paymentInfo.text,
    );
    try {
      final repo = ref.read(storyRepositoryProvider);
      String id;
      if (_isEdit) {
        await repo.update(_original!, draft,
            newImage: _image, imageExt: _imageExt, removeImage: _removeImage);
        id = _original!.id;
      } else {
        id = await repo.create(draft, image: _image, imageExt: _imageExt);
      }
      ref.invalidate(feedProvider);
      if (!mounted) return;
      if (_isEdit) {
        context.pop();
      } else {
        context.pushReplacement('/story/$id');
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEdit && !_loaded) {
      final async = ref.watch(storyDetailProvider(widget.storyId!));
      return async.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
        data: (s) {
          _fill(s);
          return _buildForm(context);
        },
      );
    }
    return _buildForm(context);
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final existingImage = !_removeImage ? _original?.imageUrl : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Editar historia' : 'Contá tu historia')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            if (!_isEdit)
              Text(
                'Contá con tus palabras lo que estás viviendo y qué necesitás. '
                'No pedimos documentación: tu historia es lo importante. '
                'Evitá publicar datos personales como teléfono, dirección exacta o DNI.',
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: 20),
            // Imagen
            GestureDetector(
              onTap: _pickImage,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 190,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: _image != null
                      ? Image.memory(_image!, fit: BoxFit.cover, width: double.infinity)
                      : existingImage != null
                          ? CachedNetworkImage(
                              imageUrl: existingImage, fit: BoxFit.cover, width: double.infinity)
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_outlined,
                                    size: 40, color: theme.colorScheme.primary),
                                const SizedBox(height: 8),
                                const Text('Agregar una foto (opcional)'),
                              ],
                            ),
                ),
              ),
            ),
            if (_image != null || existingImage != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    _image = null;
                    _removeImage = true;
                  }),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Quitar foto'),
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (v) => Validators.lengthBetween(v, 5, 120, 'Título'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<StoryCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: [
                for (final c in StoryCategory.values)
                  DropdownMenuItem(
                    value: c,
                    child: Row(children: [Icon(c.icon, size: 20), const SizedBox(width: 8), Text(c.label)]),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? 'Elegí una categoría' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _body,
              minLines: 8,
              maxLines: 20,
              maxLength: 10000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Tu historia',
                alignLabelWithHint: true,
                hintText: '¿Qué está pasando? ¿Qué necesitás? ¿Cómo puede ayudarte la comunidad?',
              ),
              validator: (v) => Validators.lengthBetween(v, 20, 10000, 'Historia'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _location,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Ubicación aproximada (opcional)',
                hintText: 'Ej: Rosario, Santa Fe',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Text('Colaboración económica', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Si necesitás dinero, indicá cómo pueden enviártelo. Los aportes llegan '
              'directamente a vos; MANO A MANO no retiene ni cobra comisiones.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            RadioGroup<PaymentMethod>(
              groupValue: _payment,
              onChanged: (v) => setState(() => _payment = v!),
              child: Column(children: [
                for (final m in PaymentMethod.values)
                  RadioListTile<PaymentMethod>(
                    contentPadding: EdgeInsets.zero,
                    value: m,
                    title: Text(m.label),
                  ),
              ]),
            ),
            if (_payment != PaymentMethod.none) ...[
              TextFormField(
                controller: _paymentInfo,
                maxLength: 300,
                keyboardType:
                    _payment == PaymentMethod.link ? TextInputType.url : TextInputType.text,
                decoration: InputDecoration(
                  labelText: _payment == PaymentMethod.link ? 'Link de pago' : 'Alias, CBU o CVU',
                  hintText: _payment == PaymentMethod.link
                      ? 'https://link.mercadopago.com.ar/…'
                      : 'mi.alias.mp',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Completá este dato';
                  if (_payment == PaymentMethod.link) {
                    final uri = Uri.tryParse(v.trim());
                    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
                      return 'Ingresá un link válido que empiece con https://';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _goal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Objetivo en pesos (opcional)',
                  prefixText: r'$ ',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = double.tryParse(v.replaceAll('.', '').replaceAll(',', '.'));
                  if (n == null || n <= 0) return 'Ingresá un monto válido';
                  return null;
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(_isEdit ? 'Guardar cambios' : 'Publicar historia'),
            ),
          ],
        ),
      ),
    );
  }
}
