sealed class BlockhashException implements Exception {
  const BlockhashException();
}

final class InvalidBlockhashLength extends BlockhashException {
  const InvalidBlockhashLength(this.actualBytes);

  final int actualBytes;
}

final class InvalidBlockhashEncoding extends BlockhashException {
  const InvalidBlockhashEncoding();
}
