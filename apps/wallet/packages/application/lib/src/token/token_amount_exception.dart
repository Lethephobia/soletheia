sealed class TokenAmountException implements Exception {
  const TokenAmountException();
}

final class NegativeTokenAmount extends TokenAmountException {
  const NegativeTokenAmount(this.value);

  final BigInt value;
}
