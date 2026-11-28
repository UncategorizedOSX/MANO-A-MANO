import 'package:material_ui/material_ui.dart';

import '../../domain/story.dart';
import '../../../../core/theme/app_icons.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category});
  final StoryCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pill(
      icon: category.icon,
      label: category.label,
      bg: scheme.secondaryContainer,
      fg: scheme.onSecondaryContainer,
    );
  }
}

/// Siempre dice "declarada": la plataforma no verifica la urgencia.
class UrgencyBadge extends StatelessWidget {
  const UrgencyBadge({super.key, required this.urgency, this.showDeclared = false});
  final Urgency urgency;
  final bool showDeclared;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final urgent = urgency == Urgency.urgent;
    return _Pill(
      icon: urgent ? AppIcons.urgent : AppIcons.schedule,
      label: showDeclared ? 'Urgencia declarada: ${urgency.label}' : urgency.label,
      bg: urgent ? scheme.tertiaryContainer : scheme.surfaceContainerHighest,
      fg: urgent ? scheme.onTertiaryContainer : scheme.onSurfaceVariant,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final StoryStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Pill(
      icon: switch (status) {
        StoryStatus.completed => AppIcons.resolved,
        StoryStatus.closed => AppIcons.lock,
        StoryStatus.hidden => AppIcons.hidden,
        StoryStatus.active => AppIcons.active,
      },
      label: status.label,
      bg: status == StoryStatus.completed ? scheme.primary : scheme.surfaceContainerHighest,
      fg: status == StoryStatus.completed ? scheme.onPrimary : scheme.onSurfaceVariant,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.bg, required this.fg});
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
          ),
        ),
      ],
    ),
  );
}
