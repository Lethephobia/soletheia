import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_holding_reader.dart';

part 'token_holdings.g.dart';

@riverpod
Stream<List<TokenHolding>> tokenHoldings(
  Ref ref,
  RpcEndpoint endpoint,
  AccountAddress owner,
) {
  return ref.watch(tokenHoldingReaderProvider(endpoint)).watchByOwner(owner);
}
