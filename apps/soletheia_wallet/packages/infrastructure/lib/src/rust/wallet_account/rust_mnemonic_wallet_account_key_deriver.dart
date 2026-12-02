import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/derive_mnemonic_wallet_account_keys.dart'
    as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/keypair/derivation_path.dart' as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_passphrase.dart'
    as rust;
import '../../rust_bridge/application/storage/mnemonic_id.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustMnemonicWalletAccountKeyDeriver
    implements MnemonicWalletAccountKeyDeriver {
  const RustMnemonicWalletAccountKeyDeriver();

  @override
  Future<AccountAddress> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required AccountAddress existingAddress,
    required DerivationPath existingPath,
    required DerivationPath newPath,
  }) async {
    final address = await rust.deriveMnemonicWalletAccountKeys(
      mnemonicId: rust.MnemonicId(value: rust.U8Array16(mnemonicId.bytes)),
      passphrase: rust.MnemonicPassphrase(value: passphrase.value),
      existingAddress: rust.AccountAddress(
        value: rust.U8Array32(existingAddress.bytes),
      ),
      existingPath: rust.DerivationPath.parse(value: existingPath.value),
      newPath: rust.DerivationPath.parse(value: newPath.value),
    );
    return AccountAddress(address.value.inner);
  }
}
