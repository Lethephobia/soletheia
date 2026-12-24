import '../account/account_address.dart';

abstract interface class WalletAccountSelectionStore {
  Future<AccountAddress?> read();
  Future<void> write(AccountAddress? address);
}
