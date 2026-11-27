import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'mnemonic_account_derivation_status.dart';

part 'mnemonic_account_derivation_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class MnemonicAccountDerivationViewState
    with _$MnemonicAccountDerivationViewState {
  const MnemonicAccountDerivationViewState._();

  const factory MnemonicAccountDerivationViewState({
    required String path,
    required List<String> suggestedPaths,
    Account? pendingAccount,
    @Default('') String passphrase,
    DerivationPathException? pathError,
    @Default(MnemonicAccountDerivationStatus.idle)
    MnemonicAccountDerivationStatus status,
  }) = _MnemonicAccountDerivationViewState;

  bool get isBusy => status == MnemonicAccountDerivationStatus.busy;
  bool get hasChanges {
    return passphrase.isNotEmpty || path != suggestedPaths.first;
  }

  bool get isFormLocked => isBusy || pendingAccount != null;
  bool get canSubmit =>
      !isBusy && status != MnemonicAccountDerivationStatus.succeeded;
}
