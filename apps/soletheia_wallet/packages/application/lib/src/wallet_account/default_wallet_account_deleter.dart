import '../account/account_address.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import 'wallet_account_deleter.dart';
import 'wallet_account_key_deleter.dart';
import 'wallet_account_repository.dart';

final class DefaultWalletAccountDeleter implements WalletAccountDeleter {
  const DefaultWalletAccountDeleter(
    this._keyDeleter,
    this._repository,
    this._unitOfWorkFactory,
  );

  final WalletAccountKeyDeleter _keyDeleter;
  final WalletAccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<bool> delete(AccountAddress address) async {
    return _unitOfWorkFactory.run((uow) async {
      final result = await _repository.delete(uow, address);
      await _keyDeleter.delete(address, unusedMnemonic: result.unusedMnemonic);
      return result.isEmpty;
    });
  }
}
