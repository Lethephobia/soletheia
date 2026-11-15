import 'account.dart';

/// The keys exist on this device, so only metadata persistence needs retrying.
final class MnemonicAccountCreatorException implements Exception {
  const MnemonicAccountCreatorException(this.account, this.cause);

  final Account account;
  final Exception cause;
}
