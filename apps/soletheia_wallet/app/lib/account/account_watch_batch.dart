import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import 'account_reader.dart';
import 'address_watch_batch.dart';

part 'account_watch_batch.g.dart';

@riverpod
AddressWatchBatch<Account?> accountWatchBatch(Ref ref) {
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  return AddressWatchBatch(
    ref.watch(accountReaderProvider(endpoint)).watchMany,
  );
}
