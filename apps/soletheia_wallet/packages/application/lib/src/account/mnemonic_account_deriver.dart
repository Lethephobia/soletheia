import '../mnemonic/mnemonic_id.dart';
import '../mnemonic/mnemonic_passphrase.dart';
import 'account.dart';
import 'derivation_path.dart';

abstract interface class MnemonicAccountDeriver {
  /// Derives and saves another account for a stored mnemonic.
  Future<Account> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  });

  /// Retries metadata persistence after the keypair was saved.
  Future<void> retrySave(Account account);
}
