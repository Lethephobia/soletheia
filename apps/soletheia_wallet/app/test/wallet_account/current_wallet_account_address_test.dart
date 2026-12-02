import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/wallet_account.dart';

import '../support/test_wallet_account_selection_store.dart';
import '../support/wallet_account_test_container.dart';

void main() {
  test(
    'repairs a stale preference and clears it after the last deletion',
    () async {
      final walletAccount = WalletAccount(
        address: AccountAddress(Uint8List(32)),
      );
      final store = TestWalletAccountSelectionStore()
        ..address = AccountAddress(Uint8List(32)..[0] = 1);
      final repository = TestWalletAccountRepository();
      await repository.save(const TestUnitOfWork(), walletAccount);
      final container = await walletAccountTestContainer(
        repository: repository,
        walletAccountStore: store,
      );

      expect(
        await container.read(currentWalletAccountAddressProvider.future),
        walletAccount.address,
      );
      expect(await store.read(), walletAccount.address);

      await repository.delete(const TestUnitOfWork(), walletAccount.address);
      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .restore();
      expect(
        await container.read(currentWalletAccountAddressProvider.future),
        isNull,
      );
      expect(await store.read(), isNull);
    },
  );
}
