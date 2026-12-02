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
    if (pending.status case MnemonicWalletAccountImportSaveFailed(
      :final walletAccount,
    )) {
      state = pending.copyWith(
        status: MnemonicWalletAccountImportStatus.saving(walletAccount),
      );
      await _completeImport(() async {
        await ref
            .read(mnemonicWalletAccountImporterProvider)
            .retrySave(walletAccount);
        return walletAccount;
      });
      return;
    }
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
    await _completeImport(() async {
      return ref
          .read(mnemonicWalletAccountImporterProvider)
          .import(
            phrase: pending.phrase,
            passphrase: MnemonicPassphrase(pending.passphrase),
            derivationPath: path,
          );
    });
  }

  Future<void> _completeImport(
    Future<WalletAccount> Function() operation,
  ) async {
    try {
      final selection = ref.read(currentWalletAccountAddressProvider.notifier);
      final walletAccount = await operation();
      try {
        await selection.select(walletAccount.address);
      } on Exception catch (error) {
        throw MnemonicWalletAccountImporterException(walletAccount, error);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountImportStatus.succeeded(
          walletAccount.mnemonicDerivation!.mnemonicId,
        ),
        passphrase: '',
        phrase: '',
      );
    } on MnemonicWalletAccountImporterException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: MnemonicWalletAccountImportStatus.saveFailed(
          error.walletAccount,
        ),
        passphrase: '',
        phrase: '',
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
