import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import 'mint_account_watch_batch.dart';
import 'token_display_info_query.dart';

part 'mint_account.g.dart';

@Riverpod(retry: noRetry)
Stream<({MintAccount mint, TokenDisplayInfoQuery query})?> mintAccount(
  Ref ref,
  MintAccountAddress address,
) {
  return ref.watch(mintAccountWatchBatchProvider).watch(address.value);
}
