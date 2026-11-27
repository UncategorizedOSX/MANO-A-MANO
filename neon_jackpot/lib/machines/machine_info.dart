import 'package:material_ui/material_ui.dart';

/// Identidad visual y de catálogo de una máquina (sin matemática).
/// La matemática vive en `assets/machines/<id>/math.json`.
class MachineInfo {
  const MachineInfo({
    required this.id,
    required this.name,
    required this.tagline,
    required this.colors,
    required this.glyph,
    required this.features,
    required this.lines,
    this.badge,
    this.playable = false,
  });

  final String id;
  final String name;
  final String tagline;

  /// [fondo oscuro, color principal, acento].
  final List<Color> colors;

  /// Símbolo insignia dibujado en la tarjeta del lobby.
  final String glyph;
  final List<String> features;
  final int lines;
  final String? badge;

  /// Si su motor y presentación ya están implementados (etapas 2 y 3).
  final bool playable;

  String get mathAsset => 'assets/machines/$id/math.json';
}
