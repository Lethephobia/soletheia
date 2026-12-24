sealed class ClusterProgressReaderException implements Exception {
  const ClusterProgressReaderException();
}

final class ClusterProgressReadFailed extends ClusterProgressReaderException {
  const ClusterProgressReadFailed();
}
