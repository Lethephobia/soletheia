import '../token/token_metadata_account.dart';
import 'account.dart';
import 'account_address.dart';
import 'other_data_account.dart';

abstract interface class AccountReader {
  /// Emits null when the address has no account on the selected cluster.
  Stream<Account?> watchByAddress(AccountAddress address);

  /// Reads metadata exposed by the account's owner, or null if unsupported.
  Future<TokenMetadataAccount?> readExternalMetadata(OtherDataAccount account);
}
