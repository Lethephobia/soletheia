sealed class AssociatedTokenAccountAddressDeriverException
    implements Exception {
  const AssociatedTokenAccountAddressDeriverException();
}

final class AssociatedTokenAccountAddressDerivationFailed
    extends AssociatedTokenAccountAddressDeriverException {
  const AssociatedTokenAccountAddressDerivationFailed(this.cause);

  final Exception cause;
}
