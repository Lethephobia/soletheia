import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import 'cluster_mints_query.dart';
import 'token_registry.dart';

part 'token_registry_entries.g.dart';

@Riverpod(retry: retryRead)
Future<Map<MintAccountAddress, TokenRegistryEntry>> tokenRegistryEntries(
  Ref ref,
  ClusterMintsQuery query,
) {
  return ref
      .watch(tokenRegistryProvider)
      .lookupMany(query.cluster, query.mints);
}
