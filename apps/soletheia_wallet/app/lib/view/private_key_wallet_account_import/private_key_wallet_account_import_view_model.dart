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
    if (pending.status case PrivateKeyWalletAccountImportSaveFailed(
      :final walletAccount,
    )) {
      state = pending.copyWith(
        status: PrivateKeyWalletAccountImportStatus.saving(walletAccount),
      );
      await _completeImport(() async {
        await ref
            .read(privateKeyWalletAccountImporterProvider)
            .retrySave(walletAccount);
        return walletAccount;
      });
      return;
    }
    if (pending.privateKey.trim().isEmpty) {
      state = pending.copyWith(hasPrivateKeyError: true);
      return;
    }
    state = pending.copyWith(
      status: const PrivateKeyWalletAccountImportStatus.importing(),
    );
    await _completeImport(() async {
      return ref
          .read(privateKeyWalletAccountImporterProvider)
          .import(privateKey: pending.privateKey);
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
        throw PrivateKeyWalletAccountImporterException(walletAccount, error);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        status: const PrivateKeyWalletAccountImportStatus.succeeded(),
        privateKey: '',
      );
    } on PrivateKeyWalletAccountImporterException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: PrivateKeyWalletAccountImportStatus.saveFailed(
          error.walletAccount,
        ),
        privateKey: '',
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
