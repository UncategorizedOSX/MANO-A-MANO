import 'package:material_ui/material_ui.dart';

/// Reglas de publicación. Se muestran antes de publicar y se reutilizarán en
/// Ayuda / Preguntas frecuentes.
const communityRules = <(IconData, String, String)>[
  (Icons.verified_user_outlined, 'Contá tu propia historia, con la verdad',
      'Publicá sólo situaciones reales que vivís vos o alguien a quien acompañás con su permiso.'),
  (Icons.block, 'Nada de engaños',
      'Están prohibidas las historias falsas, exageradas para conseguir dinero, duplicadas para confundir '
          'o las que usan fotos ajenas.'),
  (Icons.person_off_outlined, 'No te hagas pasar por otra persona',
      'La suplantación de identidad lleva a la suspensión de la cuenta.'),
  (Icons.privacy_tip_outlined, 'Cuidá los datos sensibles',
      'No publiques tu dirección exacta, documentos, diagnósticos completos ni datos o fotos que permitan '
          'identificar a niñas, niños o adolescentes.'),
  (Icons.gavel_outlined, 'Moderación',
      'Cualquier persona puede denunciar una publicación. El equipo la revisa y, ante una denuncia seria, '
          'puede limitarla preventivamente dejando registrado el motivo.'),
  (Icons.info_outline, 'Sin verificación previa',
      'MANO A MANO no verifica cada historia antes de publicarla. Las colaboraciones son voluntarias.'),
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
            Text('Reglas de la comunidad',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
