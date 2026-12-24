import 'package:application/wallet_account.dart';
import 'package:infrastructure/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../preferences.dart';

part 'wallet_account_selection_store.g.dart';

@Riverpod(keepAlive: true)
WalletAccountSelectionStore walletAccountSelectionStore(Ref ref) {
  return PreferencesWalletAccountSelectionStore(
    ref.watch(sharedPreferencesAsyncProvider),
  );
}
