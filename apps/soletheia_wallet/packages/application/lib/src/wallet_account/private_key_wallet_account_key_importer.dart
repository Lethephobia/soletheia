import '../account/account_address.dart';

abstract interface class PrivateKeyWalletAccountKeyImporter {
  /// Validates and stores a Solana keypair, returning its public address.
  Future<AccountAddress> import({required String privateKey});
}
