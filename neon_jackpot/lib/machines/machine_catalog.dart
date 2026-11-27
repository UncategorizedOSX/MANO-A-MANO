import 'package:material_ui/material_ui.dart';

import 'machine_info.dart';

/// Catálogo completo: todas las máquinas visibles desde el primer ingreso,
/// sin niveles ni desbloqueos.
abstract final class MachineCatalog {
  static const all = <MachineInfo>[
    MachineInfo(
      id: 'neon_seven',
      name: 'NEON SEVEN',
      tagline: 'Sietes eléctricos y comodines x2',
      colors: [Color(0xFF1A0530), Color(0xFFFF3DCB), Color(0xFF3DF2FF)],
      glyph: '7',
      features: ['Wilds x2 y x3', 'Giros gratis x3', 'Rueda hasta x1000'],
      lines: 20,
      badge: 'NUEVA',
    ),
    MachineInfo(
      id: 'triple_nova',
      name: 'TRIPLE NOVA',
      tagline: 'Clásica de 3 rodillos con wilds x2 y x5',
      colors: [Color(0xFF14031F), Color(0xFFFFC94D), Color(0xFFFF2E4D)],
      glyph: '✦',
      features: ['Wilds x2 · x5 = x10', 'Cualquier BAR', 'Rueda superior'],
      lines: 5,
      badge: 'CLÁSICA',
    ),
    MachineInfo(
      id: 'star_fruits',
      name: 'STAR FRUITS',
      tagline: 'Frutas de bar con retener y avances',
      colors: [Color(0xFF04210C), Color(0xFF7DFF9B), Color(0xFFFFC94D)],
      glyph: '♣',
      features: ['3×3 · 5 líneas', 'Retener', 'Avances'],
      lines: 5,
      badge: 'DE BAR',
    ),
    MachineInfo(
      id: 'pharaoh_gold',
      name: 'PHARAOH GOLD',
      tagline: 'Tesoros del desierto dorado',
      colors: [Color(0xFF1F1405), Color(0xFFFFC94D), Color(0xFF2EC4B6)],
      glyph: '☥',
      features: ['Scatter expansivo', 'Giros gratis', 'Elige tu tesoro'],
      lines: 20,
    ),
    MachineInfo(
      id: 'vegas_royale',
      name: 'VEGAS ROYALE',
      tagline: 'El brillo clásico del Strip',
      colors: [Color(0xFF200508), Color(0xFFFF2E4D), Color(0xFFFFC94D)],
      glyph: '♛',
      features: ['Multiplicador x5', 'Giros gratis', 'Ruleta bonus'],
      lines: 25,
      badge: 'POPULAR',
    ),
    MachineInfo(
      id: 'ocean_treasure',
      name: 'OCEAN TREASURE',
      tagline: 'Perlas y cofres en las profundidades',
      colors: [Color(0xFF021A26), Color(0xFF2EE6C9), Color(0xFF4D8BFF)],
      glyph: '◈',
      features: ['Wilds pegajosos', 'Giros gratis', 'Cofres bonus'],
      lines: 20,
    ),
    MachineInfo(
      id: 'cyber_x',
      name: 'CYBER X',
      tagline: 'Hackeá el sistema, multiplicá el premio',
      colors: [Color(0xFF040B1C), Color(0xFF3DF2FF), Color(0xFF9DFF3D)],
      glyph: 'X',
      features: ['Multiplicador progresivo', 'Giros gratis', 'Bonus glitch'],
      lines: 25,
    ),
    MachineInfo(
      id: 'dragon_jackpot',
      name: 'DRAGON JACKPOT',
      tagline: 'El fuego del dragón guarda x1000',
      colors: [Color(0xFF1C0303), Color(0xFFFF6A1F), Color(0xFFFFC94D)],
      glyph: '龍',
      features: ['Símbolo expansivo', 'Giros gratis con reactivación', 'Alta volatilidad'],
      lines: 25,
      badge: 'x1000',
    ),
    MachineInfo(
      id: 'galaxy_coins',
      name: 'GALAXY COINS',
      tagline: 'Monedas que se fijan y re-giran',
      colors: [Color(0xFF06031C), Color(0xFF9D7BFF), Color(0xFFFFC94D)],
      glyph: '◎',
      features: ['6 monedas = bonus', '3 re-giros que se reinician', 'Mini · Minor · Major · Grand'],
      lines: 25,
    ),
    MachineInfo(
      id: 'cosmic_cascade',
      name: 'COSMIC CASCADE',
      tagline: 'Las gemas caen y los multiplicadores crecen',
      colors: [Color(0xFF020F1F), Color(0xFF3DFFB4), Color(0xFFB04DFF)],
      glyph: '❖',
      features: ['Hasta 117.649 formas', 'Cascadas', 'Multiplicador creciente en giros gratis'],
      lines: 0,
    ),
  ];

  static MachineInfo byId(String id) => all.firstWhere((m) => m.id == id, orElse: () => all.first);
}
