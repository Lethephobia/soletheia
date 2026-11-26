import '../mnemonic/mnemonic_passphrase.dart';
import '../mnemonic/mnemonic_wordlist.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import '../vanity/vanity_search_progress.dart';
import 'account.dart';
import 'account_repository.dart';
import 'derivation_path.dart';
import 'mnemonic_account_creation_mode.dart';
import 'mnemonic_account_creator.dart';
import 'mnemonic_account_creator_exception.dart';
import 'mnemonic_account_key_creator.dart';
import 'mnemonic_derivation.dart';

final class DefaultMnemonicAccountCreator implements MnemonicAccountCreator {
  const DefaultMnemonicAccountCreator(
    this._keyCreator,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicAccountKeyCreator _keyCreator;
  final AccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<Account> create({
    required MnemonicWordlist wordlist,
    required MnemonicAccountCreationMode mode,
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
    final account = Account(
      address: keys.address,
      mnemonicDerivation: MnemonicDerivation(
        mnemonicId: keys.mnemonicId,
        derivationPath: derivationPath,
      ),
    );
    await retrySave(account);
    return account;
  }

  @override
  Future<void> retrySave(Account account) async {
    try {
      await _unitOfWorkFactory.run((uow) => _repository.save(uow, account));
    } on Exception catch (error) {
      throw MnemonicAccountCreatorException(account, error);
    }
  }
}
