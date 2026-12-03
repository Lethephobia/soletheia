import 'package:application/application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'mnemonic_wallet_account_creation_status.freezed.dart';

@freezed
sealed class MnemonicWalletAccountCreationStatus
    with _$MnemonicWalletAccountCreationStatus {
  const factory MnemonicWalletAccountCreationStatus.idle() =
      MnemonicWalletAccountCreationIdle;

  const factory MnemonicWalletAccountCreationStatus.creating() =
      MnemonicWalletAccountCreating;

  const factory MnemonicWalletAccountCreationStatus.searching(
    VanitySearchProgress progress,
  ) = MnemonicWalletAccountSearching;

  const factory MnemonicWalletAccountCreationStatus.saving(
    WalletAccount walletAccount,
  ) = MnemonicWalletAccountSaving;

  const factory MnemonicWalletAccountCreationStatus.creationFailed() =
      MnemonicWalletAccountCreationFailed;

  const factory MnemonicWalletAccountCreationStatus.saveFailed(
    WalletAccount walletAccount,
  ) = MnemonicWalletAccountSaveFailed;

  const factory MnemonicWalletAccountCreationStatus.succeeded(
    MnemonicId mnemonicId,
  ) = MnemonicWalletAccountCreationSucceeded;
}
