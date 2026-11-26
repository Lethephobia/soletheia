import '../mnemonic/mnemonic_passphrase.dart';
import '../mnemonic/mnemonic_wordlist.dart';
import '../vanity/vanity_search_progress.dart';
import 'account.dart';
import 'derivation_path.dart';
import 'mnemonic_account_creation_mode.dart';

abstract interface class MnemonicAccountCreator {
  /// Creates the keys, persists the account and selects it.
  Future<Account> create({
    required MnemonicWordlist wordlist,
    required MnemonicAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  });

  /// Retries metadata persistence after the keys were saved.
  Future<void> retrySave(Account account);
}
