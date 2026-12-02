import '../account/account_address.dart';
import '../mnemonic/mnemonic_id.dart';
import '../mnemonic/mnemonic_passphrase.dart';
import 'derivation_path.dart';

abstract interface class MnemonicWalletAccountKeyDeriver {
  Future<AccountAddress> derive({
    required MnemonicId mnemonicId,
    required MnemonicPassphrase passphrase,
    required AccountAddress existingAddress,
    required DerivationPath existingPath,
    required DerivationPath newPath,
  });
}
