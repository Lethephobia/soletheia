import 'package:application/account.dart';

class TestAccountSelectionStore implements AccountSelectionStore {
  AccountAddress? address;

  @override
  Future<AccountAddress?> read() async => address;

  @override
  Future<void> write(AccountAddress? address) async {
    this.address = address;
  }
}
