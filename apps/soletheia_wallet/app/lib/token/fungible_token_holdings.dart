import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'fungible_token_holding_reader.dart';
import 'no_retry.dart';
import '../account/account_network_query.dart';

part 'fungible_token_holdings.g.dart';

// The reader keeps polling and listening for updates after a stream error.
@Riverpod(retry: noRetry)
Stream<List<FungibleTokenHolding>> fungibleTokenHoldings(
  Ref ref,
  AccountNetworkQuery query,
) {
  return ref
      .watch(fungibleTokenHoldingReaderProvider(query.endpoint))
      .watchByOwner(query.address);
}
