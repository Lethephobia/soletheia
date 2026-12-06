import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'fungible_token_holding_reader.dart';

part 'fungible_token_holdings.g.dart';

@Riverpod(retry: noRetry)
Stream<List<FungibleTokenHolding>> fungibleTokenHoldings(
  Ref ref,
  WalletAccountNetworkQuery query,
) {
  final reader = ref.watch(fungibleTokenHoldingReaderProvider(query.endpoint));
  return watchWithRetry(() => reader.watchByOwner(query.address));
}
