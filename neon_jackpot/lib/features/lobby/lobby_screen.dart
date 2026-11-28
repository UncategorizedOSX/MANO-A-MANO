import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/neon_theme.dart';
import '../../core/widgets/balance_chip.dart';
import '../../core/widgets/neon_background.dart';
import '../../core/widgets/neon_text.dart';
import '../../machines/machine_catalog.dart';
import '../wallet/wallet_controller.dart';
import 'machine_card.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(walletProvider);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 900 ? 4 : (width >= 600 ? 3 : 2);

    return Scaffold(
      body: NeonBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      const _Avatar(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(child: BalanceChip(balance: balance)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _Hero()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(child: NeonText('TODAS LAS MÁQUINAS', color: NeonColors.violet, size: 15)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${MachineCatalog.all.length} disponibles',
                        style: const TextStyle(color: NeonColors.textDim, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverGrid.builder(
                  itemCount: MachineCatalog.all.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, i) {
                    final info = MachineCatalog.all[i];
                    return MachineCard(
                      key: ValueKey(info.id),
                      info: info,
                      index: i,
                      onTap: () => context.push('/machine/${info.id}'),
                    );
                  },
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Text(
                    'Fichas virtuales sin valor real. Acá no se apuesta plata '
                    'ni se canjean premios.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: NeonColors.textDim, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [NeonColors.violet, NeonColors.magenta]),
          border: Border.all(color: NeonColors.gold, width: 2),
        ),
        child: const Icon(Icons.person, color: Colors.white),
      ),
      const SizedBox(width: 10),
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jugador', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          Text('Invitado', style: TextStyle(color: NeonColors.textDim, fontSize: 11)),
        ],
      ),
    ],
  );
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(16, 24, 16, 20),
    child: FittedBox(
      child: Column(
        children: [
          NeonText('NEON', color: NeonColors.magenta, size: 44),
          GoldText('JACKPOT', size: 40),
          SizedBox(height: 8),
          Text(
            'Premios de hasta x1000 · Todas las máquinas abiertas, sin vueltas',
            style: TextStyle(color: NeonColors.textDim, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}
