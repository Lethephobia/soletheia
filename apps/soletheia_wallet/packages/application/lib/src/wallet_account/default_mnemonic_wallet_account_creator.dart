import '../mnemonic/mnemonic_passphrase.dart';
import '../mnemonic/mnemonic_wordlist.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import '../vanity/vanity_search_progress.dart';
import 'derivation_path.dart';
import 'mnemonic_derivation.dart';
import 'mnemonic_wallet_account_creation_mode.dart';
import 'mnemonic_wallet_account_creator.dart';
import 'mnemonic_wallet_account_creator_exception.dart';
import 'mnemonic_wallet_account_key_creator.dart';
import 'wallet_account.dart';
import 'wallet_account_repository.dart';

final class DefaultMnemonicWalletAccountCreator
    implements MnemonicWalletAccountCreator {
  const DefaultMnemonicWalletAccountCreator(
    this._keyCreator,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicWalletAccountKeyCreator _keyCreator;
  final WalletAccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<WalletAccount> create({
    required MnemonicWordlist wordlist,
    required MnemonicWalletAccountCreationMode mode,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
    Future<void>? vanitySearchCancellation,
    void Function(VanitySearchProgress?)? onVanitySearchProgress,
  }) async {
    final keys = await _keyCreator.create(
      wordlist: wordlist,
      mode: mode,
      passphrase: passphrase,
      derivationPath: derivationPath,
      vanitySearchCancellation: vanitySearchCancellation,
      onVanitySearchProgress: onVanitySearchProgress,
    );
    final walletAccount = WalletAccount(
      address: keys.address,
      mnemonicDerivation: MnemonicDerivation(
        mnemonicId: keys.mnemonicId,
        derivationPath: derivationPath,
      ),
    );
    await retrySave(walletAccount);
    return walletAccount;
  }

  @override
  Future<void> retrySave(WalletAccount walletAccount) async {
    try {
      await _unitOfWorkFactory.run(
        (uow) => _repository.save(uow, walletAccount),
      );
    } on Exception catch (error) {
      throw MnemonicWalletAccountCreatorException(walletAccount, error);
    }
  }
}
