import '../account/account_address.dart';

abstract interface class WalletAccountDeleter {
  /// Deletes the account and its unshared keys. Returns true if no accounts remain.
  Future<bool> delete(AccountAddress address);
}
