import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/import_mnemonic_wallet_account_keys.dart'
    as rust;
import '../../rust_bridge/application/keypair/derivation_path.dart' as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_passphrase.dart'
    as rust;

final class RustMnemonicWalletAccountKeyImporter
    implements MnemonicWalletAccountKeyImporter {
  const RustMnemonicWalletAccountKeyImporter();

  @override
  Future<MnemonicWalletAccount> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final keys = await rust.importMnemonicWalletAccountKeys(
      phrase: phrase,
      passphrase: rust.MnemonicPassphrase(value: passphrase.value),
      derivationPath: rust.DerivationPath.parse(value: derivationPath.value),
    );
    return MnemonicWalletAccount(
      address: AccountAddress(keys.address.value.inner),
      mnemonicId: MnemonicId(keys.mnemonicId.value.inner),
    );
  }
}
