import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'mint_account_reader.dart';

part 'mint_account.g.dart';

@Riverpod(retry: noRetry)
Stream<MintAccount?> mintAccount(Ref ref, MintAccountAddress address) {
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(mintAccountReaderProvider(endpoint));
  return watchWithRetry(() => reader.watchMany({address}))
      .map((accounts) => accounts[address]);
}
