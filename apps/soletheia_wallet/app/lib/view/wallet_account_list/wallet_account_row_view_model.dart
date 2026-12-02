import 'package:application/application.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'wallet_account_row_view_model.g.dart';

@riverpod
class WalletAccountRowViewModel extends _$WalletAccountRowViewModel {
  @override
  bool build(AccountAddress address) => false;

  Future<PrivateKey> exportPrivateKey() {
    return ref.read(privateKeyExporterProvider).export(address);
  }

  Future<void> copyAddress() {
    return Clipboard.setData(ClipboardData(text: address.toBase58()));
  }

  Future<({bool empty, bool removedGroup})> deleteWalletAccount(
    MnemonicId? mnemonicId,
  ) async {
    state = true;
    try {
      final repository = ref.read(walletAccountRepositoryProvider);
      final selection = ref.read(currentWalletAccountAddressProvider.notifier);
      final empty = await ref
          .read(walletAccountDeleterProvider)
          .delete(address);
      await selection.restore();
      if (empty) {
        return (empty: empty, removedGroup: false);
      }
      final remaining = await repository.watchAll().first;
      return (
        empty: false,
        removedGroup: !remaining.any(
          (item) => item.mnemonicDerivation?.mnemonicId == mnemonicId,
        ),
      );
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
