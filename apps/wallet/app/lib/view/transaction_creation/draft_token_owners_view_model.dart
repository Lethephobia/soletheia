import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'draft_token_owners_view_model.g.dart';

/// Retain owners resolved by the form for the lifetime of the current draft.
@riverpod
class DraftTokenOwnersViewModel extends _$DraftTokenOwnersViewModel {
  @override
  Map<(MintAccountAddress, TokenAccountAddress), AccountAddress> build() {
    ref.watch(currentWalletAccountNetworkQueryProvider);
    return const {};
  }

  void record({
    required TokenAccount source,
    ResolvedTransferCheckedDestination? destination,
  }) {
    state = {
      ...state,
      (source.mint, source.address): source.owner,
      if (destination != null)
        (source.mint, destination.address): destination.owner,
    };
  }
}
