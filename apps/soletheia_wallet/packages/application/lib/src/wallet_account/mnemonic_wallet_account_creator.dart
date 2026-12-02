import '../mnemonic/mnemonic_passphrase.dart';
import '../mnemonic/mnemonic_wordlist.dart';
import '../vanity/vanity_search_progress.dart';
import 'derivation_path.dart';
import 'mnemonic_wallet_account_creation_mode.dart';
import 'wallet_account.dart';

abstract interface class MnemonicWalletAccountCreator {
  /// Creates the keys, persists the account and selects it.
  Future<WalletAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  });

  /// Retries metadata persistence after the keys were saved.
  Future<void> retrySave(WalletAccount walletAccount);
}
