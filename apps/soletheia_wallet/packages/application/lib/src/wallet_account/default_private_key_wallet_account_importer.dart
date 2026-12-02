import '../unit_of_work/unit_of_work_factory.dart';
import 'private_key_wallet_account_importer.dart';
import 'private_key_wallet_account_importer_exception.dart';
import 'private_key_wallet_account_key_importer.dart';
import 'wallet_account.dart';
import 'wallet_account_repository.dart';

final class DefaultPrivateKeyWalletAccountImporter
    implements PrivateKeyWalletAccountImporter {
  const DefaultPrivateKeyWalletAccountImporter(
    this._keyImporter,
    this._repository,
    this._unitOfWorkFactory,
  );

  final PrivateKeyWalletAccountKeyImporter _keyImporter;
  final WalletAccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<WalletAccount> import({required String privateKey}) async {
    final address = await _keyImporter.import(privateKey: privateKey);
    final walletAccount = WalletAccount(address: address);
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
      throw PrivateKeyWalletAccountImporterException(walletAccount, error);
    }
  }
}
