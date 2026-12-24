import '../account/account_address.dart';
import '../mnemonic/mnemonic_id.dart';
import '../unit_of_work/unit_of_work.dart';
import 'wallet_account.dart';

/// Persists the wallet's accounts on this device.
abstract interface class WalletAccountRepository {
  /// Emits the stored accounts on subscription and after changes.
  Stream<List<WalletAccount>> watchAll();

  /// Removes the metadata and reports which mnemonic lost its last reference.
  Future<({MnemonicId? unusedMnemonic, bool isEmpty})> delete(
    UnitOfWork uow,
    AccountAddress address,
  );

  /// Inserts or updates [account] by its address.
  Future<void> save(UnitOfWork uow, WalletAccount walletAccount);
}
