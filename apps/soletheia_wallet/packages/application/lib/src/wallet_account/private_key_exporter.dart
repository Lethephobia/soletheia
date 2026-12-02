import '../account/account_address.dart';
import 'private_key.dart';

/// Exports the Solana keypair as a Base58 string accepted by private key import.
abstract interface class PrivateKeyExporter {
  Future<PrivateKey> export(AccountAddress address);
}
