import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'account_repository.dart';
import 'account_selection_store.dart';

part 'current_account_address.g.dart';

@Riverpod(keepAlive: true)
class CurrentAccountAddress extends _$CurrentAccountAddress {
  Future<void> _pending = Future.value();

  @override
  Future<AccountAddress?> build() {
    return _resolve(
      ref.watch(accountRepositoryProvider),
      ref.watch(accountSelectionStoreProvider),
    );
  }

  Future<AccountAddress?> _resolve(
    AccountRepository repository,
    AccountSelectionStore store,
  ) async {
    final accounts = await repository.watchAll().first;
    final stored = await store.read();
    if (accounts.any((account) => account.address == stored)) return stored;
    final address = accounts.firstOrNull?.address;
    if (address != stored) await store.write(address);
    return address;
  }

  Future<void> restore() {
    return _update(() {
      return _resolve(
        ref.read(accountRepositoryProvider),
        ref.read(accountSelectionStoreProvider),
      );
    });
  }

  Future<void> select(AccountAddress address) {
    return _update(() async {
      final accounts = await ref
          .read(accountRepositoryProvider)
          .watchAll()
          .first;
      if (!accounts.any((account) => account.address == address)) {
        throw const AccountNotFoundException();
      }
      await ref.read(accountSelectionStoreProvider).write(address);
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
