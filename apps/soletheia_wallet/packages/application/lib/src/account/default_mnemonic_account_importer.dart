import '../mnemonic/mnemonic_passphrase.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import 'account.dart';
import 'account_repository.dart';
import 'mnemonic_account_importer_exception.dart';
import 'derivation_path.dart';
import 'mnemonic_account_importer.dart';
import 'mnemonic_account_key_importer.dart';
import 'mnemonic_derivation.dart';

final class DefaultMnemonicAccountImporter implements MnemonicAccountImporter {
  const DefaultMnemonicAccountImporter(
    this._keyImporter,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicAccountKeyImporter _keyImporter;
  final AccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<Account> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final keys = await _keyImporter.import(
      phrase: phrase,
      passphrase: passphrase,
      derivationPath: derivationPath,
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
      throw MnemonicAccountImporterException(account, error);
    }
  }
}
