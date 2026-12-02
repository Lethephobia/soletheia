import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'mnemonic_wallet_account_import_status.dart';

part 'mnemonic_wallet_account_import_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class MnemonicWalletAccountImportViewState
    with _$MnemonicWalletAccountImportViewState {
  const MnemonicWalletAccountImportViewState._();

  const factory MnemonicWalletAccountImportViewState({
    @Default('') String phrase,
    @Default(false) bool hasPhraseError,
    @Default('') String passphrase,
    @Default(MnemonicWalletAccountImportViewState.defaultPath) String path,
    DerivationPathException? pathError,
    @Default(MnemonicWalletAccountImportStatus.idle())
    MnemonicWalletAccountImportStatus status,
  }) = _MnemonicWalletAccountImportViewState;

  static const defaultPath = "m/44'/501'/0'/0'";

  bool get hasChanges {
    return phrase.isNotEmpty || passphrase.isNotEmpty || path != defaultPath;
  }

  bool get isFormLocked {
    return status is! MnemonicWalletAccountImportIdle &&
        status is! MnemonicWalletAccountImportFailed;
  }

  bool get keysImported {
    return status is MnemonicWalletAccountImportSaveFailed ||
        status is MnemonicWalletAccountImportSaving ||
        status is MnemonicWalletAccountImportSucceeded;
  }

  bool get canSubmit {
    return !isFormLocked || status is MnemonicWalletAccountImportSaveFailed;
  }
}
