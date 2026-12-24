import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/import_private_key_wallet_account_keys.dart'
    as rust;

final class RustPrivateKeyWalletAccountKeyImporter
    implements PrivateKeyWalletAccountKeyImporter {
  const RustPrivateKeyWalletAccountKeyImporter();

  @override
  Future<AccountAddress> import({required String privateKey}) async {
    final address = await rust.importPrivateKeyWalletAccountKeys(
      privateKey: privateKey,
    );
    return AccountAddress(address.value.inner);
  }
}
