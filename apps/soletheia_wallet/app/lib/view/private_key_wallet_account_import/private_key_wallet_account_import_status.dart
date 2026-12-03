import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'private_key_wallet_account_import_status.freezed.dart';

@freezed
sealed class PrivateKeyWalletAccountImportStatus
    with _$PrivateKeyWalletAccountImportStatus {
  const factory PrivateKeyWalletAccountImportStatus.idle() =
      PrivateKeyWalletAccountImportIdle;

  const factory PrivateKeyWalletAccountImportStatus.importing() =
      PrivateKeyWalletAccountImporting;

  const factory PrivateKeyWalletAccountImportStatus.saving(
    WalletAccount walletAccount,
  ) = PrivateKeyWalletAccountImportSaving;

  const factory PrivateKeyWalletAccountImportStatus.importFailed() =
      PrivateKeyWalletAccountImportFailed;

  const factory PrivateKeyWalletAccountImportStatus.saveFailed(
    WalletAccount walletAccount,
  ) = PrivateKeyWalletAccountImportSaveFailed;

  const factory PrivateKeyWalletAccountImportStatus.succeeded() =
      PrivateKeyWalletAccountImportSucceeded;
}
