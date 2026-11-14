import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/view/account_switch/account_switch_status.dart';
import 'package:soletheia/view/account_switch/account_switch_view_model.dart';

import '../../support/account_test_container.dart';

import '../../support/test_account_selection_store.dart';

class _PendingStore extends TestAccountSelectionStore {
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
      final repository = TestAccountRepository();
      final store = _PendingStore();
      final address = AccountAddress(Uint8List(32));
      store.address = address;
      await repository.save(const TestUnitOfWork(), Account(address: address));
      final container = await accountTestContainer(
        repository: repository,
        accountStore: store,
      );
      final viewState = container.listen(
        accountSwitchViewModelProvider,
        (_, _) {},
      );
      final model = container.read(accountSwitchViewModelProvider.notifier);

      final first = model.selectAccount(address);
      expect(viewState.read().status, AccountSwitchStatus.selecting);
      await model.selectAccount(address);
      await Future<void>.delayed(Duration.zero);
      final other = Account(address: AccountAddress(Uint8List(32)..[0] = 1));
      await repository.save(const TestUnitOfWork(), other);
      await Future<void>.delayed(Duration.zero);
      expect(viewState.read().accounts.requireValue, contains(other));
      expect(viewState.read().currentAddress, address);
      expect(viewState.read().status, AccountSwitchStatus.selecting);
      expect(store.requests, hasLength(1));
      store.requests.single.completeError(const AccountNotFoundException());
      await first;
      expect(viewState.read().status, AccountSwitchStatus.failed);

      final retry = model.selectAccount(address);
      await Future<void>.delayed(Duration.zero);
      store.requests.last.complete();
      await retry;
      expect(viewState.read().status, AccountSwitchStatus.selected);
    },
  );
}
