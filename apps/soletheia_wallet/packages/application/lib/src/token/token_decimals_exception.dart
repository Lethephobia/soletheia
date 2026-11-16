sealed class TokenDecimalsException implements Exception {
  const TokenDecimalsException();
}

final class TokenDecimalsOutOfRange extends TokenDecimalsException {
  const TokenDecimalsOutOfRange(this.value);

  final int value;
}
