import 'wallet_account.dart';

/// The keys exist on this device, so only metadata persistence needs retrying.
final class MnemonicWalletAccountImporterException implements Exception {
  const MnemonicWalletAccountImporterException(this.walletAccount, this.cause);

  final WalletAccount walletAccount;
  final Exception cause;
}
