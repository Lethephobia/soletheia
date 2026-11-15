import 'account.dart';

/// The keys exist on this device, so only metadata persistence needs retrying.
final class MnemonicAccountDeriverException implements Exception {
  const MnemonicAccountDeriverException(this.account, this.cause);

  final Account account;
  final Exception cause;
}
