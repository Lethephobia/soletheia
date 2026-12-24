import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/fungible_token_holdings.dart';
import '../../token/sol_balance.dart';
import '../../token/token_display_info_query.dart';
import '../../token/token_display_infos.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
import 'token_list_view_state.dart';

part 'token_list_view_model.g.dart';

@riverpod
class TokenListViewModel extends _$TokenListViewModel {
  @override
  FutureOr<TokenListViewState?> build({AccountAddress? owner}) {
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .requireValue;
    if (query == null) return null;
    final address = owner ?? query.address;
    final sol = ref.watch(solBalanceProvider(query, address));
    final holdings = ref.watch(fungibleTokenHoldingsProvider(query, address));
    final lamports = sol.requireValue;
    final window = holdings.requireValue;
    final tokens = window.entries;
    final infos = <MintAccountAddress, TokenDisplayInfo>{};
    for (final page in tokens.slices(FungibleTokenHoldingWindow.pageSize)) {
      final mints = {for (final token in page) token.mintAccount};
      final resolved = ref
          .watch(
            tokenDisplayInfosProvider(
              TokenDisplayInfoQuery(query.cluster, mints),
            ),
          )
          .value;
      for (final mint in mints) {
        infos[mint.address] =
            resolved?[mint.address] ??
            TokenDisplayInfo(
              name: mint.metadata?.name,
              symbol: mint.metadata?.symbol,
            );
      }
    }
    return TokenListViewState(
      lamports: lamports,
      tokens: tokens,
      displayInfos: infos,
      nextCursor: window.nextCursor,
      isLoadingMore: window.isLoadingMore,
      inspected: window.inspected,
      isRetrying: sol.hasError || holdings.hasError,
    );
  }

  void loadMore(MintAccountAddress cursor) {
    final query = ref.read(currentWalletAccountNetworkQueryProvider).value;
    if (query == null || state.value?.nextCursor != cursor) return;
    ref
        .read(
          fungibleTokenHoldingsProvider(query, owner ?? query.address).notifier,
        )
        .loadMore(cursor);
  }

  void include(MintAccountAddress mint) {
    final query = ref.read(currentWalletAccountNetworkQueryProvider).value;
    if (query == null) return;
    ref
        .read(
          fungibleTokenHoldingsProvider(query, owner ?? query.address).notifier,
        )
        .include(mint);
  }
}
