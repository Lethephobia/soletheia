import 'account.dart';

/// The keys exist on this device, so only metadata persistence needs retrying.
final class PrivateKeyAccountImporterException implements Exception {
  const PrivateKeyAccountImporterException(this.account, this.cause);

  final Account account;
  final Exception cause;
}
