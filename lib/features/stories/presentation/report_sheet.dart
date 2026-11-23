import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/errors.dart';
import '../../../core/widgets/common.dart';
import '../data/story_repository.dart';

const _reasons = {
  'fraude': 'Posible fraude o engaño',
  'spam': 'Spam o publicidad',
  'odio': 'Discurso de odio o acoso',
  'contenido_inapropiado': 'Contenido inapropiado',
  'datos_personales': 'Expone datos personales de terceros',
  'otro': 'Otro motivo',
};

Future<void> showReportSheet(
  BuildContext context,
  WidgetRef ref, {
  required String targetType,
  required String targetId,
}) async {
  String? reason;
  final details = TextEditingController();
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Denunciar', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Tu denuncia es confidencial. El equipo de moderación la revisará.'),
            RadioGroup<String>(
              groupValue: reason,
              onChanged: (v) => setState(() => reason = v),
              child: Column(
                children: [
                  for (final e in _reasons.entries)
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: e.key,
                      title: Text(e.value),
                    ),
                ],
              ),
            ),
            TextField(
              controller: details,
              maxLength: 1000,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Detalles (opcional)'),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: reason == null ? null : () => Navigator.pop(ctx, true),
              child: const Text('Enviar denuncia'),
            ),
          ],
        ),
      ),
    ),
  );
  if (sent != true || reason == null) return;
  try {
    await ref
        .read(storyRepositoryProvider)
        .report(
          targetType: targetType,
          targetId: targetId,
          reason: reason!,
          details: details.text.trim().isEmpty ? null : details.text.trim(),
        );
    if (context.mounted) showSnack(context, 'Gracias. Recibimos tu denuncia.');
  } catch (e) {
    if (context.mounted) showSnack(context, friendlyError(e));
  }
}
