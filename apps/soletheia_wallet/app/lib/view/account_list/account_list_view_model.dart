import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import 'account_list_entry.dart';
import 'account_switch_status.dart';
import 'account_list_view_state.dart';

part 'account_list_view_model.g.dart';

@riverpod
class AccountListViewModel extends _$AccountListViewModel {
  @override
  AccountListViewState build() {
    final accounts = ref.listen(accountsProvider, (_, next) {
      state = state.copyWith(entries: next.whenData(AccountListEntry.group));
    });
    return AccountListViewState(
      selectedAddress: ref.read(currentAccountAddressProvider).value,
      entries: accounts.read().whenData(AccountListEntry.group),
    );
  }

  void clearSelection() {
    state = state.copyWith(selectedAddress: null);
  }

  Future<bool> selectAccount(AccountAddress address) async {
    if (state.status == AccountSwitchStatus.selecting) return false;
    state = state.copyWith(status: AccountSwitchStatus.selecting);
    try {
      await ref.read(currentAccountAddressProvider.notifier).select(address);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(status: AccountSwitchStatus.failed);
      }
      return false;
    }
    if (ref.mounted) {
      state = state.copyWith(status: AccountSwitchStatus.selected);
    }
    return true;
  }
}
