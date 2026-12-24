sealed class AccountReaderException implements Exception {
  const AccountReaderException();
}

final class AccountReadFailed extends AccountReaderException {
  const AccountReadFailed(this.cause);

  final Exception cause;
}
