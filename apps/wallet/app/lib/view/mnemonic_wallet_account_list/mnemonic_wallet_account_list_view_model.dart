import 'package:application/mnemonic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../mnemonic.dart';
import '../wallet_account_list/wallet_account_list_entry.dart';
import '../wallet_account_list/wallet_account_list_view_model.dart';

part 'mnemonic_wallet_account_list_view_model.g.dart';

@riverpod
class MnemonicWalletAccountListViewModel
    extends _$MnemonicWalletAccountListViewModel {
  @override
  AsyncValue<WalletAccountListEntry?> build(String mnemonicId) {
    final entries = ref.watch(
      walletAccountListViewModelProvider.select((state) => state.entries),
    );
    return entries.whenData((groups) {
      return groups
          .where((entry) => entry.encodedMnemonicId == mnemonicId)
          .firstOrNull;
    });
  }

  Future<Mnemonic> exportMnemonic(MnemonicId id) {
    return ref.read(mnemonicExporterProvider).export(id);
  }
}
