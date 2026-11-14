import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import 'account_switch_status.dart';
import 'account_switch_view_state.dart';

part 'account_switch_view_model.g.dart';

@riverpod
class AccountSwitchViewModel extends _$AccountSwitchViewModel {
  @override
  AccountSwitchViewState build() {
    final accounts = ref.listen(accountsProvider, (_, next) {
      state = state.copyWith(accounts: next);
    });
    final current = ref.listen(currentAccountAddressProvider, (_, next) {
      state = state.copyWith(currentAddress: next.value);
    });
    return AccountSwitchViewState(
      accounts: accounts.read(),
      currentAddress: current.read().value,
    );
  }

  Future<void> selectAccount(AccountAddress address) async {
    if (state.status == AccountSwitchStatus.selecting) return;
    state = state.copyWith(status: AccountSwitchStatus.selecting);
    try {
      await ref.read(currentAccountAddressProvider.notifier).select(address);
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(status: AccountSwitchStatus.failed);
      }
      return;
    }
    if (ref.mounted) {
      state = state.copyWith(status: AccountSwitchStatus.selected);
    }
  }
}
