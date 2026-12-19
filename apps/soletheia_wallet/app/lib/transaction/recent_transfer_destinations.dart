import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import 'transfer_destination_history_repository.dart';

part 'recent_transfer_destinations.g.dart';

@Riverpod(retry: retryRead)
Stream<List<AccountAddress>> recentTransferDestinations(
  Ref ref,
  Cluster cluster,
  AccountAddress source,
) {
  return ref
      .watch(transferDestinationHistoryRepositoryProvider)
      .watchRecent(cluster, source: source);
}
