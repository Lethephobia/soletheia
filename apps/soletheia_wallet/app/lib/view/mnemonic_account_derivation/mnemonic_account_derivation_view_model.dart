import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:infrastructure/rust.dart'
    show MnemonicAccountKeyDeriverError, KeypairStoreError;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import 'mnemonic_account_derivation_status.dart';
import 'mnemonic_account_derivation_view_state.dart';

part 'mnemonic_account_derivation_view_model.g.dart';

@riverpod
class MnemonicAccountDerivationViewModel
    extends _$MnemonicAccountDerivationViewModel {
  static const _suggestionCount = 3;

  @override
  MnemonicAccountDerivationViewState build(String mnemonicId) {
    final accounts = ref.read(accountsProvider).value ?? [];
    final used = {
      for (final account in accounts)
        if (account.mnemonicDerivation case final derivation?)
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
    return MnemonicAccountDerivationViewState(
      path: paths.first,
      suggestedPaths: paths,
    );
  }

  void setPassphrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      passphrase: value,
      status: MnemonicAccountDerivationStatus.idle,
    );
  }

  void setPath(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      path: value,
      pathError: null,
      status: MnemonicAccountDerivationStatus.idle,
    );
  }

  Future<void> derive() async {
    if (!state.canSubmit) return;
    final service = ref.read(mnemonicAccountDeriverProvider);
    final pending = state.pendingAccount;
    final selection = ref.read(currentAccountAddressProvider.notifier);
    try {
      final Account account;
      if (pending != null) {
        state = state.copyWith(status: MnemonicAccountDerivationStatus.busy);
        await service.retrySave(pending);
        account = pending;
      } else {
        final path = DerivationPath.parse(state.path);
        final passphrase = MnemonicPassphrase(state.passphrase);
        state = state.copyWith(status: MnemonicAccountDerivationStatus.busy);
        account = await service.derive(
          mnemonicId: MnemonicId(base58.decode(mnemonicId)),
          passphrase: passphrase,
          derivationPath: path,
        );
      }
      try {
        await selection.select(account.address);
      } on Exception catch (error) {
        throw MnemonicAccountDeriverException(account, error);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicAccountDerivationStatus.succeeded,
        passphrase: '',
        pendingAccount: null,
      );
    } on DerivationPathException catch (error) {
      state = state.copyWith(pathError: error);
    } on MnemonicAccountDeriverException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicAccountDerivationStatus.saveFailed,
        pendingAccount: error.account,
        passphrase: '',
      );
    } on MnemonicAccountKeyDeriverError catch (error) {
      if (!ref.mounted) return;
      final status = switch (error) {
        const MnemonicAccountKeyDeriverError.addressMismatch() =>
          MnemonicAccountDerivationStatus.mismatch,
        const MnemonicAccountKeyDeriverError.keypairStorage(
          KeypairStoreError.alreadyExists(),
        ) =>
          MnemonicAccountDerivationStatus.duplicate,
        _ => MnemonicAccountDerivationStatus.failed,
      };
      state = state.copyWith(status: status);
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(status: MnemonicAccountDerivationStatus.failed);
    }
  }
}
