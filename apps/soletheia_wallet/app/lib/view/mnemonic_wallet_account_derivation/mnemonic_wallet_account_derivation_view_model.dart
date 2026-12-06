import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:infrastructure/rust.dart'
    show MnemonicWalletAccountKeyDeriverError, KeypairStoreError;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'mnemonic_wallet_account_derivation_status.dart';
import 'mnemonic_wallet_account_derivation_view_state.dart';

part 'mnemonic_wallet_account_derivation_view_model.g.dart';

@riverpod
class MnemonicWalletAccountDerivationViewModel
    extends _$MnemonicWalletAccountDerivationViewModel {
  static const _suggestionCount = 3;

  @override
  MnemonicWalletAccountDerivationViewState build(String mnemonicId) {
    final walletAccounts = ref.read(walletAccountsProvider).value ?? [];
    final used = {
      for (final walletAccount in walletAccounts)
        if (walletAccount.mnemonicDerivation case final derivation?)
          if (base58.encode(derivation.mnemonicId.bytes) == mnemonicId)
            derivation.derivationPath.value,
    };
    final paths = <String>[];
    for (var index = 0; paths.length < _suggestionCount; index++) {
      final path = DerivationPath.bip44(
        account: Bip44AccountIndex(index),
        change: Bip44ChangeIndex(0),
      ).value;
      if (!used.contains(path)) paths.add(path);
    }
    return MnemonicWalletAccountDerivationViewState(
      path: paths.first,
      suggestedPaths: paths,
    );
  }

  void setPassphrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      passphrase: value,
      status: MnemonicWalletAccountDerivationStatus.idle,
    );
  }

  void setPath(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      path: value,
      pathError: null,
      status: MnemonicWalletAccountDerivationStatus.idle,
    );
  }

  Future<void> derive() async {
    if (!state.canSubmit) return;
    final service = ref.read(mnemonicWalletAccountDeriverProvider);
    try {
      final path = DerivationPath.parse(state.path);
      final passphrase = MnemonicPassphrase(state.passphrase);
      state = state.copyWith(
        status: MnemonicWalletAccountDerivationStatus.busy,
      );
      WalletAccount walletAccount;
      var needsSave = false;
      try {
        walletAccount = await service.derive(
          mnemonicId: MnemonicId(base58.decode(mnemonicId)),
          passphrase: passphrase,
          derivationPath: path,
        );
      } on MnemonicWalletAccountDeriverException catch (error) {
        walletAccount = error.walletAccount;
        needsSave = true;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountDerivationStatus.saving,
        passphrase: '',
      );
      await completeWalletAccountAddition(
        ref,
        walletAccount,
        retrySave: needsSave ? service.retrySave : null,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountDerivationStatus.succeeded,
      );
    } on DerivationPathException catch (error) {
      state = state.copyWith(pathError: error);
    } on MnemonicWalletAccountKeyDeriverError catch (error) {
      if (!ref.mounted) return;
      final status = switch (error) {
        const MnemonicWalletAccountKeyDeriverError.addressMismatch() =>
          MnemonicWalletAccountDerivationStatus.mismatch,
        const MnemonicWalletAccountKeyDeriverError.keypairStorage(
          KeypairStoreError.alreadyExists(),
        ) =>
          MnemonicWalletAccountDerivationStatus.duplicate,
        _ => MnemonicWalletAccountDerivationStatus.failed,
      };
      state = state.copyWith(status: status);
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountDerivationStatus.failed,
      );
    }
  }
}
