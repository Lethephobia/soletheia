sealed class TokenGroupSizeException implements Exception {
  const TokenGroupSizeException();
}

final class TokenGroupSizeOutOfRange extends TokenGroupSizeException {
  const TokenGroupSizeOutOfRange(this.value);

  final BigInt value;
}
