import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'no_retry.dart';
import 'token_holding_reader.dart';
import 'token_balance_query.dart';

part 'token_holdings.g.dart';

// The reader keeps polling and listening for updates after a stream error.
@Riverpod(retry: noRetry)
Stream<List<TokenHolding>> tokenHoldings(Ref ref, TokenBalanceQuery query) {
  return ref
      .watch(tokenHoldingReaderProvider(query.endpoint))
      .watchByOwner(query.owner);
}
