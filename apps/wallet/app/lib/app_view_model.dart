import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'wallet_account.dart';

part 'app_view_model.g.dart';

@riverpod
class AppViewModel extends _$AppViewModel {
  @override
  bool build() {
    // Once routing starts, later wallet refreshes must not unmount the router.
    final accounts = ref.listen(walletAccountsProvider, (_, next) {
      if (next is AsyncData) state = true;
    });
    return accounts.read() is AsyncData;
  }
}
