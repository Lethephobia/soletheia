import 'dart:async';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'fungible_token_holding_reader.dart';

part 'fungible_token_holdings.g.dart';

@Riverpod(retry: noRetry)
class FungibleTokenHoldings extends _$FungibleTokenHoldings {
  late StreamController<FungibleTokenHoldingRequest> _requests;

  @override
  Stream<FungibleTokenHoldingWindow> build(
    WalletAccountNetworkQuery query,
    AccountAddress owner, {
    bool all = false,
  }) {
    final current = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .requireValue;
    if (current != query) return const Stream.empty();
    final reader = ref.watch(fungibleTokenHoldingReaderProvider);
    if (all) return watchWithRetry(() => reader.watchByOwner(owner));
    final requests = StreamController<FungibleTokenHoldingRequest>.broadcast();
    _requests = requests;
    ref.onDispose(requests.close);
    FungibleTokenHoldingWindow? previous;
    return watchWithRetry(
      () => reader.watchByOwner(
        owner,
        requests: requests.stream,
        previous: previous,
      ),
    ).map((window) {
      previous = window;
      return window;
    });
  }

  void loadMore(MintAccountAddress cursor) {
    if (state.value?.nextCursor != cursor) return;
    _requests.add(FungibleTokenHoldingRequest.after(cursor));
  }

  void include(MintAccountAddress mint) {
    _requests.add(FungibleTokenHoldingRequest.include(mint));
  }
}
