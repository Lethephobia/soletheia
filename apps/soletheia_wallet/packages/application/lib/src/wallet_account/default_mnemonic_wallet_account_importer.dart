import '../mnemonic/mnemonic_passphrase.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import 'derivation_path.dart';
import 'mnemonic_derivation.dart';
import 'mnemonic_wallet_account_importer.dart';
import 'mnemonic_wallet_account_importer_exception.dart';
import 'mnemonic_wallet_account_key_importer.dart';
import 'wallet_account.dart';
import 'wallet_account_repository.dart';

final class DefaultMnemonicWalletAccountImporter
    implements MnemonicWalletAccountImporter {
  const DefaultMnemonicWalletAccountImporter(
    this._keyImporter,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicWalletAccountKeyImporter _keyImporter;
  final WalletAccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<WalletAccount> import({
    required String phrase,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final keys = await _keyImporter.import(
      phrase: phrase,
      passphrase: passphrase,
      derivationPath: derivationPath,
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
      throw MnemonicWalletAccountImporterException(walletAccount, error);
    }
  }
}
