sealed class LamportsException implements Exception {
  const LamportsException();
}

final class NegativeLamports extends LamportsException {
  const NegativeLamports(this.value);

  final BigInt value;
}
