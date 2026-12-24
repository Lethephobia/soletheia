import '../account/account_address.dart';
import '../mnemonic/mnemonic_id.dart';

abstract interface class WalletAccountKeyDeleter {
  Future<void> delete(AccountAddress address, {MnemonicId? unusedMnemonic});
}
