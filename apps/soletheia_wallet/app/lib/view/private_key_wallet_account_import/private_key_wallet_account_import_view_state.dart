import 'package:freezed_annotation/freezed_annotation.dart';

import 'private_key_wallet_account_import_status.dart';

part 'private_key_wallet_account_import_view_state.freezed.dart';

@Freezed(toStringOverride: false)
abstract class PrivateKeyWalletAccountImportViewState
    with _$PrivateKeyWalletAccountImportViewState {
  const PrivateKeyWalletAccountImportViewState._();

  const factory PrivateKeyWalletAccountImportViewState({
    @Default('') String privateKey,
    @Default(false) bool hasPrivateKeyError,
    @Default(PrivateKeyWalletAccountImportStatus.idle())
    PrivateKeyWalletAccountImportStatus status,
  }) = _PrivateKeyWalletAccountImportViewState;

  bool get hasChanges {
    return privateKey.isNotEmpty;
  }

  bool get isFormLocked {
    return status is! PrivateKeyWalletAccountImportIdle &&
        status is! PrivateKeyWalletAccountImportFailed;
  }

  bool get keysImported {
    return status is PrivateKeyWalletAccountImportSaveFailed ||
        status is PrivateKeyWalletAccountImportSaving ||
        status is PrivateKeyWalletAccountImportSucceeded;
  }

  bool get canSubmit {
    return !isFormLocked || status is PrivateKeyWalletAccountImportSaveFailed;
  }
}
