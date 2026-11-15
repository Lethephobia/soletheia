import '../mnemonic/mnemonic_id.dart';
import '../mnemonic/mnemonic_passphrase.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import 'account.dart';
import 'account_repository.dart';
import 'account_repository_exception.dart';
import 'mnemonic_account_deriver_exception.dart';
import 'derivation_path.dart';
import 'mnemonic_account_deriver.dart';
import 'mnemonic_account_key_deriver.dart';
import 'mnemonic_derivation.dart';

final class DefaultMnemonicAccountDeriver implements MnemonicAccountDeriver {
  const DefaultMnemonicAccountDeriver(
    this._keyDeriver,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicAccountKeyDeriver _keyDeriver;
  final AccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<Account> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final accounts = await _repository.watchAll().first;
    final existing = accounts.firstWhere(
      (account) => account.mnemonicDerivation?.mnemonicId == mnemonicId,
      orElse: () => throw const AccountNotFoundException(),
    );
    final address = await _keyDeriver.derive(
      mnemonicId: mnemonicId,
      passphrase: passphrase,
      existingAddress: existing.address,
      existingPath: existing.mnemonicDerivation!.derivationPath,
      newPath: derivationPath,
    );
    final account = Account(
      address: address,
      mnemonicDerivation: MnemonicDerivation(
        mnemonicId: mnemonicId,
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
      throw MnemonicAccountDeriverException(account, error);
    }
  }
}
