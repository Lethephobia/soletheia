import 'package:application/account.dart';
import 'package:application/wallet_account.dart';

class TestWalletAccountSelectionStore implements WalletAccountSelectionStore {
  AccountAddress? address;

  @override
  Future<AccountAddress?> read() async => address;

  @override
  Future<void> write(AccountAddress? address) async {
    this.address = address;
  }
}
