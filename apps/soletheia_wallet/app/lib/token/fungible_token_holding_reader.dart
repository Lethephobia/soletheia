import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'mint_account_reader.dart';
import 'token_account_reader.dart';

part 'fungible_token_holding_reader.g.dart';

@riverpod
FungibleTokenHoldingReader fungibleTokenHoldingReader(
  Ref ref,
  RpcEndpoint endpoint,
) {
  return DefaultFungibleTokenHoldingReader(
    ref.watch(tokenAccountReaderProvider(endpoint)),
    ref.watch(mintAccountReaderProvider(endpoint)),
  );
}
