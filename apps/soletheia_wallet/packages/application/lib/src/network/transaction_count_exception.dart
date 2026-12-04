sealed class TransactionCountException implements Exception {
  const TransactionCountException();
}

final class TransactionCountOutOfRange extends TransactionCountException {
  const TransactionCountOutOfRange(this.value);

  final BigInt value;
}
