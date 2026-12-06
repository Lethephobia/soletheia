import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import 'current_wallet_account_address.dart';
import 'wallet_account_menu_view_state.dart';
import 'wallet_accounts.dart';

part 'wallet_account_menu_view_model.g.dart';

@riverpod
WalletAccountMenuViewState walletAccountMenuViewModel(Ref ref) {
  final address = ref.watch(currentWalletAccountAddressProvider).value;
  final accounts = ref.watch(walletAccountsProvider).value;
  final current = accounts
      ?.where((account) => account.address == address)
      .firstOrNull;
  return WalletAccountMenuViewState(
    address: address,
    cluster: ref.watch(currentClusterProvider).value,
    mnemonicId: current?.mnemonicDerivation?.mnemonicId,
  );
}
