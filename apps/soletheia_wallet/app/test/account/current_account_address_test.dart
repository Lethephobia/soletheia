import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/account.dart';

import '../support/account_test_container.dart';
import '../support/test_account_selection_store.dart';

void main() {
  test(
    'repairs a stale preference and clears it after the last deletion',
    () async {
      final account = Account(address: AccountAddress(Uint8List(32)));
      final store = TestAccountSelectionStore()
        ..address = AccountAddress(Uint8List(32)..[0] = 1);
      final repository = TestAccountRepository();
      await repository.save(const TestUnitOfWork(), account);
      final container = await accountTestContainer(
        repository: repository,
        accountStore: store,
      );

      expect(
        await container.read(currentAccountAddressProvider.future),
        account.address,
      );
      expect(await store.read(), account.address);

      await repository.delete(const TestUnitOfWork(), account.address);
      await container.read(currentAccountAddressProvider.notifier).restore();
      expect(
        await container.read(currentAccountAddressProvider.future),
        isNull,
      );
      expect(await store.read(), isNull);
    },
  );
}
