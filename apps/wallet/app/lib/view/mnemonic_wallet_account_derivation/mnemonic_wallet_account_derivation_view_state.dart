import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'mnemonic_wallet_account_derivation_status.dart';

part 'mnemonic_wallet_account_derivation_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class MnemonicWalletAccountDerivationViewState
    with _$MnemonicWalletAccountDerivationViewState {
  const MnemonicWalletAccountDerivationViewState._();

  const factory MnemonicWalletAccountDerivationViewState({
    required String path,
    required List<String> suggestedPaths,
    @Default('') String passphrase,
    DerivationPathException? pathError,
    @Default(MnemonicWalletAccountDerivationStatus.idle)
    MnemonicWalletAccountDerivationStatus status,
  }) = _MnemonicWalletAccountDerivationViewState;

  bool get isBusy {
    return status == MnemonicWalletAccountDerivationStatus.busy ||
        status == MnemonicWalletAccountDerivationStatus.saving;
  }

  bool get hasChanges {
    return passphrase.isNotEmpty || path != suggestedPaths.first;
  }

  bool get isFormLocked => isBusy;

  bool get canSubmit {
    return !isBusy && status != MnemonicWalletAccountDerivationStatus.succeeded;
  }
}
