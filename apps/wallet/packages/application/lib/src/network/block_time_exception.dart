sealed class BlockTimeException implements Exception {
  const BlockTimeException();
}

final class BlockTimeOutOfRange extends BlockTimeException {
  const BlockTimeOutOfRange(this.unixSeconds);

  final int unixSeconds;
}
