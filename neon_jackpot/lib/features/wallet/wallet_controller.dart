import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Saldo inicial de cada jugador (fichas virtuales sin valor económico).
const kInitialBalance = 2000000000;

/// Etapa 1: saldo local en memoria para mostrar la UI.
/// Etapa 4: se reemplaza por el saldo autoritativo del servidor (Supabase);
/// el cliente sólo lo muestra y nunca lo modifica directamente.
class WalletController extends Notifier<int> {
  @override
  int build() => kInitialBalance;
}

final walletProvider = NotifierProvider<WalletController, int>(WalletController.new);
