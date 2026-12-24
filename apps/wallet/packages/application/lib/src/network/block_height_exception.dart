sealed class BlockHeightException implements Exception {
  const BlockHeightException();
}

final class BlockHeightOutOfRange extends BlockHeightException {
  const BlockHeightOutOfRange(this.value);

  final BigInt value;
}
