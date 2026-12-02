import '../mnemonic/mnemonic_id.dart';
import '../mnemonic/mnemonic_passphrase.dart';
import '../unit_of_work/unit_of_work_factory.dart';
import 'derivation_path.dart';
import 'mnemonic_derivation.dart';
import 'mnemonic_wallet_account_deriver.dart';
import 'mnemonic_wallet_account_deriver_exception.dart';
import 'mnemonic_wallet_account_key_deriver.dart';
import 'wallet_account.dart';
import 'wallet_account_repository.dart';
import 'wallet_account_repository_exception.dart';

final class DefaultMnemonicWalletAccountDeriver
    implements MnemonicWalletAccountDeriver {
  const DefaultMnemonicWalletAccountDeriver(
    this._keyDeriver,
    this._repository,
    this._unitOfWorkFactory,
  );

  final MnemonicWalletAccountKeyDeriver _keyDeriver;
  final WalletAccountRepository _repository;
  final UnitOfWorkFactory _unitOfWorkFactory;

  @override
  Future<WalletAccount> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required DerivationPath derivationPath,
  }) async {
    final walletAccounts = await _repository.watchAll().first;
    final existing = walletAccounts.firstWhere(
      (walletAccount) =>
          walletAccount.mnemonicDerivation?.mnemonicId == mnemonicId,
      orElse: () => throw const WalletAccountNotFoundException(),
    );
    final address = await _keyDeriver.derive(
      mnemonicId: mnemonicId,
      passphrase: passphrase,
      existingAddress: existing.address,
      existingPath: existing.mnemonicDerivation!.derivationPath,
      newPath: derivationPath,
    );
    final walletAccount = WalletAccount(
      address: address,
      mnemonicDerivation: MnemonicDerivation(
        mnemonicId: mnemonicId,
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
      throw MnemonicWalletAccountDeriverException(walletAccount, error);
    }
  }
}
