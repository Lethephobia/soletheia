import 'package:application/wallet_account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../wallet_account_list/wallet_account_list_view_model.dart';

part 'private_key_wallet_account_list_view_model.g.dart';

@riverpod
AsyncValue<List<WalletAccount>?> privateKeyWalletAccountListViewModel(Ref ref) {
  final entries = ref.watch(
    walletAccountListViewModelProvider.select((state) => state.entries),
  );
  return entries.whenData((groups) {
    return groups
        .where((group) => group.mnemonicId == null)
        .firstOrNull
        ?.walletAccounts;
  });
}
