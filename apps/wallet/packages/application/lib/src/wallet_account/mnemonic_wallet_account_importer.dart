import '../mnemonic/mnemonic_passphrase.dart';
import 'derivation_path.dart';
import 'wallet_account.dart';

abstract interface class MnemonicWalletAccountImporter {
  /// Imports the keys, persists the account and selects it.
  Future<WalletAccount> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  });

  /// Retries metadata persistence after the keys were saved.
  Future<void> retrySave(WalletAccount walletAccount);
}
