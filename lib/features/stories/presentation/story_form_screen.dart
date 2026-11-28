import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/brand/illustration.dart';
import '../../../core/media/image_processing.dart';
import '../../../core/motion/motion.dart';
import '../../../core/utils/errors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common.dart';
import '../data/story_providers.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';
import 'community_rules.dart';
import 'widgets/story_image.dart';
import '../../../core/theme/app_icons.dart';

/// "CONTÁ TU HISTORIA": crear (storyId == null) o editar.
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
  final _urgencyReason = TextEditingController();
  final _helpDescription = TextEditingController();
  final _goal = TextEditingController();
  final _paymentInfo = TextEditingController();
  StoryCategory? _category;
  Urgency _urgency = Urgency.canWait;
  final Set<HelpType> _helpTypes = {};
  PaymentMethod _payment = PaymentMethod.none;
  ProcessedImage? _image;
  bool _processingImage = false;
  bool _removeImage = false;
  bool _acceptRules = false;
  bool _saving = false;
  bool _triedSubmit = false;
  Story? _original;

  bool get _isEdit => widget.storyId != null;

  @override
  void dispose() {
    for (final c in [_title, _body, _location, _urgencyReason, _helpDescription, _goal, _paymentInfo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Story s) {
    _original = s;
    _title.text = s.title;
    _body.text = s.body;
    _location.text = s.location ?? '';
    _urgencyReason.text = s.urgencyReason ?? '';
    _helpDescription.text = s.helpDescription ?? '';
    _goal.text = s.goalAmount?.toStringAsFixed(0) ?? '';
    _paymentInfo.text = s.paymentInfo ?? '';
    _category = s.category;
    _urgency = s.urgency;
    _helpTypes
      ..clear()
      ..addAll(s.helpTypes);
    _payment = s.paymentMethod;
  }

  Future<void> _pickImage() async {
    // Se pide a 2400 px para conservar calidad; luego se optimiza en el teléfono.
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2400, imageQuality: 92);
    if (file == null) return;
    setState(() => _processingImage = true);
    try {
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 15 * 1024 * 1024) {
        throw const ImageProcessingException('La imagen es demasiado pesada. Probá con otra.');
      }
      final processed = await processStoryImage(bytes);
      if (!mounted) return;
      setState(() {
        _image = processed;
        _removeImage = false;
      });
    } catch (e) {
      if (mounted) showSnack(context, e is ImageProcessingException ? e.message : friendlyError(e));
    } finally {
      if (mounted) setState(() => _processingImage = false);
    }
  }

  static double? _parseAmount(String v) => double.tryParse(v.trim().replaceAll('.', '').replaceAll(',', '.'));

  Future<void> _submit() async {
    setState(() => _triedSubmit = true);
    final formOk = _form.currentState!.validate();
    final helpOk = _helpTypes.isNotEmpty || _payment != PaymentMethod.none;
    if (!formOk || _category == null || !helpOk) {
      showSnack(context, 'Revisá los campos marcados');
      return;
    }
    if (!_isEdit && !_acceptRules) {
      showSnack(context, 'Para publicar, aceptá las reglas de la comunidad');
      return;
    }
    setState(() => _saving = true);
    final draft = StoryDraft(
      title: _title.text,
      body: _body.text,
      category: _category!,
      helpTypes: _helpTypes.toList(),
      urgency: _urgency,
      urgencyReason: _urgencyReason.text,
      helpDescription: _helpDescription.text,
      location: _location.text,
      goalAmount: _parseAmount(_goal.text),
      paymentMethod: _payment,
      paymentInfo: _paymentInfo.text,
    );
    try {
      final repo = ref.read(storyRepositoryProvider);
      String id;
      if (_isEdit) {
        await repo.update(_original!, draft, newImage: _image, removeImage: _removeImage);
        id = _original!.id;
        ref.invalidate(storyDetailProvider(id));
      } else {
        id = await repo.create(draft, image: _image);
      }
      invalidateStoryLists(ref.invalidate);
      if (!mounted) return;
      if (_isEdit) {
        showSnack(context, 'Cambios guardados');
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
    if (_isEdit && _original == null) {
      final async = ref.watch(storyDetailProvider(widget.storyId!));
      return async.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(error: e),
        ),
        data: (s) {
          _fill(s);
          return _buildForm(context);
        },
      );
    }
    return _buildForm(context);
  }

  Widget _section(String title, {String? subtitle}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final existingImage = !_removeImage && (_original?.hasImage ?? false);
    final helpMissing = _triedSubmit && _helpTypes.isEmpty && _payment == PaymentMethod.none;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Editar historia' : 'Contá tu historia')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_isEdit)
                FadeSlideIn(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        const IllustrationView(Illustration.escribir, height: 84),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'No necesitás encontrar las palabras perfectas. Contanos qué estás viviendo '
                            'y qué tipo de ayuda necesitás. Alguien puede estar dispuesto a darte una mano.',
                            style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              _section('Tu historia'),
              TextFormField(
                controller: _title,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Ej: Necesito ayuda para el tratamiento de mi mamá',
                ),
                validator: (v) => Validators.lengthBetween(v, 5, 120, 'Título'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _body,
                minLines: 8,
                maxLines: 24,
                maxLength: 10000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Contá lo que estás viviendo',
                  alignLabelWithHint: true,
                  hintText: '¿Qué está pasando? ¿Desde cuándo? ¿Qué te ayudaría a salir adelante?',
                ),
                validator: (v) => Validators.lengthBetween(v, 20, 10000, 'Historia'),
              ),
              Text(
                'Cuidá tu privacidad: no incluyas tu dirección exacta, documentos, diagnósticos '
                'completos ni datos de niñas, niños o adolescentes.',
                style: theme.textTheme.bodySmall,
              ),

              _section('Categoría'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in StoryCategory.values)
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18),
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              if (_triedSubmit && _category == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Elegí una categoría', style: TextStyle(color: scheme.error, fontSize: 12)),
                ),

              _section('Foto', subtitle: 'Opcional. Una imagen ayuda a que tu historia se vea.'),
              GestureDetector(
                onTap: _processingImage ? null : _pickImage,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, Motion.medium),
                    child: _processingImage
                        ? Container(
                            key: const ValueKey('processing'),
                            height: 200,
                            color: scheme.surfaceContainer,
                            alignment: Alignment.center,
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 12),
                                Text('Preparando tu foto…'),
                              ],
                            ),
                          )
                        : _image != null
                        ? AspectRatio(
                            key: const ValueKey('new'),
                            aspectRatio: _image!.aspectRatio.clamp(0.8, 1.91),
                            child: Image.memory(_image!.thumb, fit: BoxFit.cover, gaplessPlayback: true),
                          )
                        : existingImage
                        ? StoryImage(key: const ValueKey('existing'), story: _original!)
                        : Container(
                            key: const ValueKey('empty'),
                            height: 200,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainer,
                              border: Border.all(color: scheme.outlineVariant),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(AppIcons.addPhoto, size: 36, color: scheme.primary),
                                const SizedBox(height: 10),
                                const Text('Elegir una foto', style: TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(
                                  'Una foto tuya o de tu situación. Quitamos la ubicación del archivo.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
              if (!_processingImage && (_image != null || existingImage))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() {
                      _image = null;
                      _removeImage = true;
                    }),
                    icon: const Icon(AppIcons.delete),
                    label: const Text('Quitar foto'),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Ubicación aproximada (opcional)',
                  hintText: 'Ej: Rosario, Santa Fe',
                  helperText: 'Ciudad o barrio. Nunca tu dirección exacta.',
                  prefixIcon: Icon(AppIcons.place),
                ),
              ),

              _section('¿Qué tan urgente es?', subtitle: 'Lo indicás vos. Nadie más puede cambiarlo.'),
              SegmentedButton<Urgency>(
                segments: [for (final u in Urgency.values) ButtonSegment(value: u, label: Text(u.label))],
                selected: {_urgency},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _urgency = v.first),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _urgencyReason,
                maxLength: 500,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Motivo de la urgencia (opcional)',
                  hintText: 'Ej: el turno de la operación es en dos semanas',
                ),
              ),

              _section('¿Cómo te pueden ayudar?', subtitle: 'Elegí todas las que quieras.'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final h in HelpType.values.where((h) => h != HelpType.dinero))
                    FilterChip(
                      avatar: Icon(h.icon, size: 18),
                      label: Text(h.label),
                      selected: _helpTypes.contains(h),
                      onSelected: (on) => setState(() => on ? _helpTypes.add(h) : _helpTypes.remove(h)),
                    ),
                ],
              ),
              if (helpMissing)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Elegí al menos una forma de ayuda o pedí colaboración económica',
                    style: TextStyle(color: scheme.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _helpDescription,
                maxLength: 1000,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Detalles de la ayuda (opcional)',
                  hintText: 'Ej: talle de ropa, qué medicamento, en qué zona podés recibir cosas',
                ),
              ),

              _section(
                'Colaboración económica',
                subtitle:
                    'Opcional. Por ahora el dinero no pasa por MANO A MANO: '
                    'te llega directo por el medio que indiques.',
              ),
              RadioGroup<PaymentMethod>(
                groupValue: _payment,
                onChanged: (v) => setState(() => _payment = v!),
                child: Column(
                  children: [
                    for (final m in PaymentMethod.values)
                      RadioListTile<PaymentMethod>(
                        contentPadding: EdgeInsets.zero,
                        value: m,
                        title: Text(m.label),
                      ),
                  ],
                ),
              ),
              if (_payment != PaymentMethod.none) ...[
                TextFormField(
                  controller: _paymentInfo,
                  maxLength: 300,
                  keyboardType: _payment == PaymentMethod.link ? TextInputType.url : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: _payment == PaymentMethod.link ? 'Link de pago' : 'Alias, CBU o CVU',
                    hintText: _payment == PaymentMethod.link
                        ? 'https://link.mercadopago.com.ar/…'
                        : 'mi.alias.mp',
                  ),
                  validator: (v) {
                    if (_payment == PaymentMethod.none) return null;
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
                    helperText: 'Podés dejarlo vacío y recibir colaboraciones sin un monto fijo.',
                    prefixText: r'$ ',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final n = _parseAmount(v);
                    if (n == null || n <= 0 || n > 999999999999) return 'Ingresá un monto válido';
                    return null;
                  },
                ),
              ],

              if (!_isEdit) ...[
                const SizedBox(height: 20),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _acceptRules,
                  onChanged: (v) => setState(() => _acceptRules = v ?? false),
                  title: const Text('Mi historia es real y acepto las reglas de la comunidad.'),
                  subtitle: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => showCommunityRules(context),
                      child: const Text('Leer las reglas'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving || _processingImage ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(_isEdit ? 'Guardar cambios' : 'Publicar mi historia'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
