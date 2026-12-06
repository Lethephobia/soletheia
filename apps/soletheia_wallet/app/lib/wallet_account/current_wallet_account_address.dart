import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import 'wallet_account_repository.dart';
import 'wallet_account_selection_store.dart';

part 'current_wallet_account_address.g.dart';

@Riverpod(keepAlive: true, retry: retryRead)
class CurrentWalletAccountAddress extends _$CurrentWalletAccountAddress {
  Future<void> _pending = Future.value();

  @override
  Future<AccountAddress?> build() {
    return _resolve(
      ref.watch(walletAccountRepositoryProvider),
      ref.watch(walletAccountSelectionStoreProvider),
    );
  }

  Future<AccountAddress?> _resolve(
    WalletAccountRepository repository,
    WalletAccountSelectionStore store,
  ) async {
    final walletAccounts = await repository.watchAll().first;
    final stored = await store.read();
    if (walletAccounts.any(
      (walletAccount) => walletAccount.address == stored,
    )) {
      return stored;
    }
    final address = walletAccounts.firstOrNull?.address;
    if (address != stored) await store.write(address);
    return address;
  }

  Future<void> restore() {
    return _update(() {
      return _resolve(
        ref.read(walletAccountRepositoryProvider),
        ref.read(walletAccountSelectionStoreProvider),
      );
    });
  }

  Future<void> select(AccountAddress address) {
    return _update(() async {
      final walletAccounts = await ref
          .read(walletAccountRepositoryProvider)
          .watchAll()
          .first;
      if (!walletAccounts.any(
        (walletAccount) => walletAccount.address == address,
      )) {
        throw const WalletAccountNotFoundException();
      }
      await ref.read(walletAccountSelectionStoreProvider).write(address);
      return address;
    });
  }

  Future<void> _update(Future<AccountAddress?> Function() operation) {
    final next = _pending.then((_) async {
      await future;
      state = AsyncData(await operation());
    });
    _pending = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
