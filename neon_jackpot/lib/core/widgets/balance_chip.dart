import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../theme/neon_theme.dart';

/// Saldo virtual siempre visible, con conteo animado cuando cambia.
class BalanceChip extends StatelessWidget {
  const BalanceChip({super.key, required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
      decoration: BoxDecoration(
        color: const Color(0xCC0B0F2A),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: NeonColors.gold.withValues(alpha: 0.8), width: 1.4),
        boxShadow: [BoxShadow(color: NeonColors.gold.withValues(alpha: 0.25), blurRadius: 14)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(size: 26),
          const SizedBox(width: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(end: balance.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(
              formatCoins(v.round()),
              key: const Key('balance-text'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: NeonColors.gold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(
        center: Alignment(-0.3, -0.4),
        colors: [Color(0xFFFFF4C2), NeonColors.gold, NeonColors.goldDeep],
      ),
      border: Border.all(color: const Color(0xFF8A5A00), width: 1),
    ),
    alignment: Alignment.center,
    child: Text(
      'N',
      style: TextStyle(fontSize: size * 0.55, fontWeight: FontWeight.w900, color: const Color(0xFF7A4A00)),
    ),
  );
}
