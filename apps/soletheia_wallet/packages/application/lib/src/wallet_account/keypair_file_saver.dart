import '../account/account_address.dart';
import 'private_key.dart';

/// Saves an authenticated account keypair in Solana CLI JSON format.
abstract interface class KeypairFileSaver {
  /// Returns false when the user cancels the system save dialog.
  Future<bool> save(AccountAddress address, PrivateKey privateKey);
}
