import 'package:application/application.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';

part 'account_row_view_model.g.dart';

@riverpod
class AccountRowViewModel extends _$AccountRowViewModel {
  @override
  bool build(AccountAddress address) => false;

  Future<String> exportPrivateKey() async {
    final key = await ref.read(privateKeyExporterProvider).export(address);
    return key.base58;
  }

  Future<void> copyAddress() {
    return Clipboard.setData(ClipboardData(text: address.toBase58()));
  }

  Future<({bool empty, bool removedGroup})> deleteAccount(
    MnemonicId? mnemonicId,
  ) async {
    state = true;
    try {
      final repository = ref.read(accountRepositoryProvider);
      final selection = ref.read(currentAccountAddressProvider.notifier);
      final empty = await ref.read(accountDeleterProvider).delete(address);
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
