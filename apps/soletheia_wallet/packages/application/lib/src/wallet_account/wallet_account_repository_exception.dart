sealed class WalletAccountRepositoryException implements Exception {
  const WalletAccountRepositoryException();
}

final class WalletAccountNotFoundException
    extends WalletAccountRepositoryException {
  const WalletAccountNotFoundException();
}
