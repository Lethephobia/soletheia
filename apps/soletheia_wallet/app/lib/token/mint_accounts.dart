import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'cluster_mints_query.dart';
import 'mint_account_reader.dart';

part 'mint_accounts.g.dart';

@Riverpod(retry: noRetry)
Stream<Map<MintAccountAddress, MintAccount>> mintAccounts(
  Ref ref,
  ClusterMintsQuery query,
  RpcEndpoint endpoint,
) {
  final reader = ref.watch(mintAccountReaderProvider(endpoint));
  return watchWithRetry(() => reader.watchMany(query.mints));
}
