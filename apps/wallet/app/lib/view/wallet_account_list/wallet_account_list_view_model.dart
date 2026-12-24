import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'wallet_account_list_entry.dart';
import 'wallet_account_list_view_state.dart';
import 'wallet_account_switch_status.dart';

part 'wallet_account_list_view_model.g.dart';

@riverpod
class WalletAccountListViewModel extends _$WalletAccountListViewModel {
  @override
  WalletAccountListViewState build() {
    final walletAccounts = ref.listen(walletAccountsProvider, (_, next) {
      state = state.copyWith(
        entries: next.whenData(WalletAccountListEntry.group),
      );
    });
    return WalletAccountListViewState(
      selectedAddress: ref.read(currentWalletAccountAddressProvider).value,
      entries: walletAccounts.read().whenData(WalletAccountListEntry.group),
    );
  }

  void clearSelection() {
    state = state.copyWith(selectedAddress: null);
  }

  Future<bool> selectWalletAccount(AccountAddress address) async {
    if (state.status == WalletAccountSwitchStatus.selecting) return false;
    state = state.copyWith(status: WalletAccountSwitchStatus.selecting);
    try {
      await ref
          .read(currentWalletAccountAddressProvider.notifier)
          .select(address);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(status: WalletAccountSwitchStatus.failed);
      }
      return false;
    }
    if (ref.mounted) {
      state = state.copyWith(status: WalletAccountSwitchStatus.selected);
    }
    return true;
  }
}
