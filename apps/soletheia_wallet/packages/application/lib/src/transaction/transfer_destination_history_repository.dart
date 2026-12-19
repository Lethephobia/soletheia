import '../account/account_address.dart';
import '../network/cluster.dart';

/// Recent destinations of successful outgoing transfers, scoped to the sender.
abstract interface class TransferDestinationHistoryRepository {
  /// Emits up to five distinct destinations, most recent first.
  Stream<List<AccountAddress>> watchRecent(
    Cluster cluster, {
    required AccountAddress source,
  });

  /// Records a destination after execution succeeds. Self-transfers are ignored.
  Future<void> record(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  });

  Future<void> remove(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  });
}
