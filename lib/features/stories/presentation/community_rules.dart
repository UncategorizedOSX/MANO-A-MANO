import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icons.dart';

/// Reglas de publicación. Se muestran antes de publicar y se reutilizarán en
/// Ayuda / Preguntas frecuentes.
const communityRules = <(IconData, String, String)>[
  (
    AppIcons.truth,
    'Contá tu propia historia, con la verdad',
    'Publicá sólo situaciones reales que vivís vos o alguien a quien acompañás con su permiso.',
  ),
  (
    AppIcons.forbidden,
    'Nada de engaños',
    'Están prohibidas las historias falsas, exageradas para conseguir dinero, duplicadas para confundir '
        'o las que usan fotos ajenas.',
  ),
  (
    AppIcons.impersonation,
    'No te hagas pasar por otra persona',
    'La suplantación de identidad lleva a la suspensión de la cuenta.',
  ),
  (
    AppIcons.privacy,
    'Cuidá los datos sensibles',
    'No publiques tu dirección exacta, documentos, diagnósticos completos ni datos o fotos que permitan '
        'identificar a niñas, niños o adolescentes.',
  ),
  (
    AppIcons.moderation,
    'Moderación',
    'Cualquier persona puede denunciar una publicación. El equipo la revisa y, ante una denuncia seria, '
        'puede limitarla preventivamente dejando registrado el motivo.',
  ),
  (
    AppIcons.info,
    'Sin verificación previa',
    'MANO A MANO no verifica cada historia antes de publicarla. Las colaboraciones son voluntarias.',
  ),
];

Future<void> showCommunityRules(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (ctx) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.75,
    builder: (ctx, scroll) => ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(
          'Reglas de la comunidad',
          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        for (final (icon, title, body) in communityRules)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: Theme.of(ctx).colorScheme.primary),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(body),
          ),
      ],
    ),
  ),
);
