import 'wallet_account.dart';

abstract interface class PrivateKeyWalletAccountImporter {
  Future<WalletAccount> import({required String privateKey});

  /// Retries metadata persistence after the keypair was saved.
  Future<void> retrySave(WalletAccount walletAccount);
}
