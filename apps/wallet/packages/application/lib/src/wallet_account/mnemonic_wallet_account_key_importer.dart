import '../mnemonic/mnemonic_passphrase.dart';
import 'derivation_path.dart';
import 'mnemonic_wallet_account.dart';

abstract interface class MnemonicWalletAccountKeyImporter {
  Future<MnemonicWalletAccount> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  });
}
