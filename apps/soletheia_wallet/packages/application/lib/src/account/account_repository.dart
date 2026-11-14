import '../mnemonic/mnemonic_id.dart';
import '../unit_of_work/unit_of_work.dart';
import 'account.dart';
import 'account_address.dart';

/// Persists the wallet's accounts on this device.
abstract interface class AccountRepository {
  /// Emits the stored accounts on subscription and after changes.
  Stream<List<Account>> watchAll();

  /// Removes the metadata and reports which mnemonic lost its last reference.
  Future<({MnemonicId? unusedMnemonic, bool isEmpty})> delete(
    UnitOfWork uow,
    AccountAddress address,
  );

  /// Inserts or updates [account] by its address.
  Future<void> save(UnitOfWork uow, Account account);
}
