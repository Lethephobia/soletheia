import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/delete_wallet_account_keys.dart'
    as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/storage/mnemonic_id.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustWalletAccountKeyDeleter implements WalletAccountKeyDeleter {
  const RustWalletAccountKeyDeleter();

  @override
  Future<void> delete(AccountAddress address, {MnemonicId? unusedMnemonic}) {
    return rust.deleteWalletAccountKeys(
      address: rust.AccountAddress(value: rust.U8Array32(address.bytes)),
      unusedMnemonic: unusedMnemonic == null
          ? null
          : rust.MnemonicId(value: rust.U8Array16(unusedMnemonic.bytes)),
    );
  }
}
