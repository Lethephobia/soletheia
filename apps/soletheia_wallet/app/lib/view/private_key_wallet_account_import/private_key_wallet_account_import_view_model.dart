import 'package:application/application.dart';
import 'package:infrastructure/rust.dart'
    show PrivateKeyWalletAccountKeyImporterError;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'private_key_wallet_account_import_status.dart';
import 'private_key_wallet_account_import_view_state.dart';

part 'private_key_wallet_account_import_view_model.g.dart';

@riverpod
class PrivateKeyWalletAccountImportViewModel
    extends _$PrivateKeyWalletAccountImportViewModel {
  @override
  PrivateKeyWalletAccountImportViewState build() {
    return const PrivateKeyWalletAccountImportViewState();
  }

  void setPrivateKey(String value) {
    if (state.isFormLocked) return;
    state = state.copyWith(
      privateKey: value,
      hasPrivateKeyError: false,
      status: const PrivateKeyWalletAccountImportStatus.idle(),
    );
  }

  Future<void> importPrivateKey() async {
    if (!state.canSubmit) return;
    final pending = state;
    if (pending.privateKey.trim().isEmpty) {
      state = pending.copyWith(hasPrivateKeyError: true);
      return;
    }
    state = pending.copyWith(
      status: const PrivateKeyWalletAccountImportStatus.importing(),
    );
    final service = ref.read(privateKeyWalletAccountImporterProvider);
    try {
      WalletAccount walletAccount;
      var needsSave = false;
      try {
        walletAccount = await service.import(privateKey: pending.privateKey);
      } on PrivateKeyWalletAccountImporterException catch (error) {
        walletAccount = error.walletAccount;
        needsSave = true;
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const PrivateKeyWalletAccountImportStatus.saving(),
        privateKey: '',
      );
      await completeWalletAccountAddition(
        ref,
        walletAccount,
        retrySave: needsSave ? service.retrySave : null,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const PrivateKeyWalletAccountImportStatus.succeeded(),
      );
    } on PrivateKeyWalletAccountKeyImporterError catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        hasPrivateKeyError:
            error ==
            const PrivateKeyWalletAccountKeyImporterError.invalidPrivateKey(),
        status: const PrivateKeyWalletAccountImportStatus.importFailed(),
      );
    } on Exception {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const PrivateKeyWalletAccountImportStatus.importFailed(),
      );
    }
  }
}
