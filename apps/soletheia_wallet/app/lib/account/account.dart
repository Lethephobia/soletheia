import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'account_reader.dart';

part 'account.g.dart';

@Riverpod(retry: noRetry)
Stream<Account?> account(Ref ref, String address) {
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(accountReaderProvider(endpoint));
  final key = AccountAddress.fromBase58(address);
  return watchWithRetry(() => reader.watchByAddress(key));
}
