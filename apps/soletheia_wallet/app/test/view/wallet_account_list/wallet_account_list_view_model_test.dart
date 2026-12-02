import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/view/wallet_account_list/wallet_account_list_view_model.dart';
import 'package:soletheia/view/wallet_account_list/wallet_account_switch_status.dart';

import '../../support/wallet_account_test_container.dart';

import '../../support/test_wallet_account_selection_store.dart';

class _PendingStore extends TestWalletAccountSelectionStore {
  final requests = <Completer<void>>[];

  @override
  Future<void> write(AccountAddress? address) {
    final request = Completer<void>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  test(
    'ignores repeated selections while saving and allows retry after failure',
    () async {
      final repository = TestWalletAccountRepository();
      final store = _PendingStore();
      final address = AccountAddress(Uint8List(32));
      store.address = address;
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: address),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
        walletAccountStore: store,
      );
      final viewState = container.listen(
        walletAccountListViewModelProvider,
        (_, _) {},
      );
      final model = container.read(walletAccountListViewModelProvider.notifier);

      final first = model.selectWalletAccount(address);
      expect(viewState.read().status, WalletAccountSwitchStatus.selecting);
      await model.selectWalletAccount(address);
      await Future<void>.delayed(Duration.zero);
      final other = WalletAccount(
        address: AccountAddress(Uint8List(32)..[0] = 1),
      );
      await repository.save(const TestUnitOfWork(), other);
      await Future<void>.delayed(Duration.zero);
      expect(
        viewState.read().entries.requireValue.expand(
          (group) => group.walletAccounts,
        ),
        contains(other),
      );
      expect(viewState.read().status, WalletAccountSwitchStatus.selecting);
      expect(store.requests, hasLength(1));
      store.requests.single.completeError(
        const WalletAccountNotFoundException(),
      );
      await first;
      expect(viewState.read().status, WalletAccountSwitchStatus.failed);

      final retry = model.selectWalletAccount(address);
      await Future<void>.delayed(Duration.zero);
      store.requests.last.complete();
      await retry;
      expect(viewState.read().status, WalletAccountSwitchStatus.selected);
    },
  );
}
