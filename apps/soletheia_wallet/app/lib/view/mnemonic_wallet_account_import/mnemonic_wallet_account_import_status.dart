import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'mnemonic_wallet_account_import_status.freezed.dart';

@freezed
sealed class MnemonicWalletAccountImportStatus
    with _$MnemonicWalletAccountImportStatus {
  const factory MnemonicWalletAccountImportStatus.idle() =
      MnemonicWalletAccountImportIdle;

  const factory MnemonicWalletAccountImportStatus.importing() =
      MnemonicWalletAccountImporting;

  const factory MnemonicWalletAccountImportStatus.saving(
    WalletAccount walletAccount,
  ) = MnemonicWalletAccountImportSaving;

  const factory MnemonicWalletAccountImportStatus.importFailed() =
      MnemonicWalletAccountImportFailed;

  const factory MnemonicWalletAccountImportStatus.saveFailed(
    WalletAccount walletAccount,
  ) = MnemonicWalletAccountImportSaveFailed;

  const factory MnemonicWalletAccountImportStatus.succeeded(
    MnemonicId mnemonicId,
  ) = MnemonicWalletAccountImportSucceeded;
}
