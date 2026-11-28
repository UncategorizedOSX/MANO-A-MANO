import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/neon_theme.dart';
import '../../core/widgets/balance_chip.dart';
import '../../core/widgets/neon_background.dart';
import '../../core/widgets/neon_text.dart';
import '../../machines/machine_info.dart';
import '../../machines/math_loader.dart';
import '../../slot_engine/slot_engine.dart';
import '../wallet/wallet_controller.dart';

/// Etapa 1: pantalla de entrada a cada máquina con su identidad y, si ya
/// existe, su tabla de premios real (leída del math.json). Los rodillos
/// jugables (Flame) llegan en la etapa 2 para NEON SEVEN y en la 3 para el resto.
class MachineScreen extends ConsumerWidget {
  const MachineScreen({super.key, required this.info});

  final MachineInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final [_, main, accent] = info.colors;
    final config = ref.watch(slotConfigProvider(info.id));

    return Scaffold(
      body: NeonBackground(
        tint: main,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      tooltip: 'Volver al lobby',
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(child: BalanceChip(balance: ref.watch(walletProvider))),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Center(
                      child: Hero(
                        tag: 'glyph-${info.id}',
                        child: Text(
                          info.glyph,
                          style: TextStyle(
                            fontSize: 96,
                            fontWeight: FontWeight.w900,
                            color: Color.lerp(main, Colors.white, 0.45),
                            shadows: [
                              Shadow(color: main, blurRadius: 24),
                              Shadow(color: accent, blurRadius: 60),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: FittedBox(child: NeonText(info.name, color: main, size: 30)),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(info.tagline, style: const TextStyle(color: NeonColors.textDim)),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Chip(info.lines > 0 ? '${info.lines} líneas' : 'Paga en cualquier lugar', main),
                        for (final f in info.features) _Chip(f, main),
                      ],
                    ),
                    const SizedBox(height: 24),
                    switch (config) {
                      AsyncData(value: final c?) => _Paytable(config: c, color: main),
                      AsyncData() => const _Notice('Esta máquina se está armando. ¡Ya viene!'),
                      AsyncError(:final error) => _Notice('Error al cargar la configuración: $error'),
                      _ => const Center(child: CircularProgressIndicator()),
                    },
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.8)),
      color: color.withValues(alpha: 0.12),
    ),
    child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
  );
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: NeonColors.panel, borderRadius: BorderRadius.circular(16)),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: NeonColors.textDim),
    ),
  );
}

/// Tabla de premios generada desde la configuración: lo que se muestra es
/// exactamente lo que paga el motor.
class _Paytable extends StatelessWidget {
  const _Paytable({required this.config, required this.color});
  final SlotConfig config;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final regular = config.symbols.where((s) => config.pays.containsKey(s.id) && !s.isWild);
    final wheel = config.bonus;
    final fs = config.freeSpins;
    final wilds = config.symbols.where((s) => s.isWild);
    final counts = {for (final t in config.pays.values) ...t.keys}.toList()..sort();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NeonColors.panel.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GoldText('TABLA DE PREMIOS', size: 18),
          const SizedBox(height: 4),
          const Text(
            'Pagos por línea, en múltiplos de la apuesta por línea.',
            style: TextStyle(color: NeonColors.textDim, fontSize: 11),
          ),
          const SizedBox(height: 10),
          for (final s in regular)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (final n in counts)
                    SizedBox(
                      width: 64,
                      child: FittedBox(
                        alignment: Alignment.centerRight,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          config.pays[s.id]![n] == null ? '—' : '$n× ${config.pays[s.id]![n]}',
                          style: const TextStyle(color: NeonColors.gold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const Divider(height: 24),
          for (final w in wilds)
            Text('${w.name}: sustituye símbolos regulares y multiplica la línea x${w.multiplier}.'),
          for (final g in config.groupPays)
            Text('${g.name}: ${g.pays.entries.map((e) => '${e.key}× ${e.value}').join(' · ')}'),
          if (fs != null) ...[
            const SizedBox(height: 6),
            Text(
              'Giros gratis: ${fs.awards.entries.map((e) => '${e.key} → ${e.value}').join(' · ')}'
              ' con premios x${fs.multiplier}. '
              'Scatter paga ${config.scatterPays.entries.map((e) => '${e.key}: x${e.value}').join(', ')} la apuesta total.',
            ),
          ],
          if (wheel != null) ...[
            const SizedBox(height: 6),
            Text(
              'Rueda bonus (${wheel.triggerCount} fichas): '
              '${wheel.segments.map((s) => 'x${s.multiplier} ${(100 * s.weight / wheel.totalWeight).toStringAsFixed(1)}%').join(' · ')}',
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Premio máximo por ronda: x${config.maxWinMultiplier} la apuesta total.',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
