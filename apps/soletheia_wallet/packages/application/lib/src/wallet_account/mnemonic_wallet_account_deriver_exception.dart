import 'wallet_account.dart';

/// The keys exist on this device, so only metadata persistence needs retrying.
final class MnemonicWalletAccountDeriverException implements Exception {
  const MnemonicWalletAccountDeriverException(this.walletAccount, this.cause);

  final WalletAccount walletAccount;
  final Exception cause;
}
