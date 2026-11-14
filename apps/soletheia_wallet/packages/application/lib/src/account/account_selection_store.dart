import 'account_address.dart';

abstract interface class AccountSelectionStore {
  Future<AccountAddress?> read();
  Future<void> write(AccountAddress? address);
}
