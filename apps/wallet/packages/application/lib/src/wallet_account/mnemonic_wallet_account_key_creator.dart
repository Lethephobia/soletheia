import '../mnemonic/mnemonic_passphrase.dart';
import '../mnemonic/mnemonic_wordlist.dart';
import '../vanity/vanity_search_progress.dart';
import 'derivation_path.dart';
import 'mnemonic_wallet_account.dart';
import 'mnemonic_wallet_account_creation_mode.dart';

abstract interface class MnemonicWalletAccountKeyCreator {
  Future<MnemonicWalletAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  });
}
