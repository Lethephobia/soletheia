sealed class RecentBlockhashException implements Exception {
  const RecentBlockhashException();
}

final class InvalidRecentBlockhashLength extends RecentBlockhashException {
  const InvalidRecentBlockhashLength(this.actualBytes);

  final int actualBytes;
}

final class InvalidRecentBlockhashEncoding extends RecentBlockhashException {
  const InvalidRecentBlockhashEncoding();
}
