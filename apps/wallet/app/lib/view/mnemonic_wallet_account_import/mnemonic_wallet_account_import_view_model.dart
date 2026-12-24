import 'package:application/application.dart';
import 'package:infrastructure/rust.dart'
    show MnemonicWalletAccountKeyImporterError_MnemonicParsing;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'mnemonic_wallet_account_import_status.dart';
import 'mnemonic_wallet_account_import_view_state.dart';

part 'mnemonic_wallet_account_import_view_model.g.dart';

@riverpod
class MnemonicWalletAccountImportViewModel
    extends _$MnemonicWalletAccountImportViewModel {
  @override
  MnemonicWalletAccountImportViewState build() {
    return const MnemonicWalletAccountImportViewState();
  }

  void setPhrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      phrase: value,
      hasPhraseError: false,
      status: const MnemonicWalletAccountImportStatus.idle(),
    );
  }

  void setPassphrase(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      passphrase: value,
      status: const MnemonicWalletAccountImportStatus.idle(),
    );
  }

  void setPath(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      path: value,
      pathError: null,
      status: const MnemonicWalletAccountImportStatus.idle(),
    );
  }

  Future<void> importMnemonic() async {
    if (!state.canSubmit) return;
    final pending = state;
    final hasPhraseError = pending.phrase.trim().isEmpty;
    final DerivationPath path;
    try {
      path = DerivationPath.parse(pending.path);
    } on DerivationPathException catch (error) {
      state = pending.copyWith(
        pathError: error,
        hasPhraseError: hasPhraseError,
      );
      return;
    }
    if (hasPhraseError) {
      state = pending.copyWith(hasPhraseError: hasPhraseError);
      return;
    }
    state = pending.copyWith(
      status: const MnemonicWalletAccountImportStatus.importing(),
    );
    final service = ref.read(mnemonicWalletAccountImporterProvider);
    try {
      WalletAccount walletAccount;
      var needsSave = false;
      try {
        walletAccount = await service.import(
          phrase: pending.phrase,
          passphrase: MnemonicPassphrase(pending.passphrase),
          derivationPath: path,
        );
      } on MnemonicWalletAccountImporterException catch (error) {
        walletAccount = error.walletAccount;
        needsSave = true;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountImportStatus.saving(),
        phrase: '',
        passphrase: '',
      );
      await completeWalletAccountAddition(
        ref,
        walletAccount,
        retrySave: needsSave ? service.retrySave : null,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountImportStatus.succeeded(
          walletAccount.mnemonicDerivation!.mnemonicId,
        ),
      );
    } on MnemonicWalletAccountKeyImporterError_MnemonicParsing {
      if (!ref.mounted) return;
      state = state.copyWith(
        hasPhraseError: true,
        status: const MnemonicWalletAccountImportStatus.importFailed(),
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const MnemonicWalletAccountImportStatus.importFailed(),
      );
    }
  }
}
