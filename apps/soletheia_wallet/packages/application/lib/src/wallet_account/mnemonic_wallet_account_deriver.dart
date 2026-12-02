import '../mnemonic/mnemonic_id.dart';
import '../mnemonic/mnemonic_passphrase.dart';
import 'derivation_path.dart';
import 'wallet_account.dart';

abstract interface class MnemonicWalletAccountDeriver {
  /// Derives and saves another account for a stored mnemonic.
  Future<WalletAccount> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  });

  /// Retries metadata persistence after the keypair was saved.
  Future<void> retrySave(WalletAccount walletAccount);
}
