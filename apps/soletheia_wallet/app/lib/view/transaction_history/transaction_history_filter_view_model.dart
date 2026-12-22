import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'transaction_history_filter.dart';

part 'transaction_history_filter_view_model.g.dart';

@riverpod
class TransactionHistoryFilterViewModel
    extends _$TransactionHistoryFilterViewModel {
  @override
  TransactionHistoryFilter? build() {
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    return query == null ? null : TransactionHistoryFilter(query.address);
  }

  bool select(TokenAccount? account) {
    final current = state;
    if (current == null ||
        current.token?.address == account?.address ||
        (account != null && account.owner != current.owner)) {
      return false;
    }
    state = TransactionHistoryFilter(
      current.owner,
      token: account == null
          ? null
          : (address: account.address, mint: account.mint),
    );
    return true;
  }
}
