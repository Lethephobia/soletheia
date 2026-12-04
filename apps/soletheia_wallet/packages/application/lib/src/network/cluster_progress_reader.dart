import 'cluster_progress.dart';

abstract interface class ClusterProgressReader {
  /// Watches the configured cluster until the listener cancels.
  ///
  /// A failed refresh can be followed by a successful snapshot on the same stream.
  Stream<ClusterProgress> watch();
}
