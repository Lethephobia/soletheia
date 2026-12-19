import '../account/account_address.dart';
import 'mint_account_address.dart';
import 'token_account_address.dart';
import 'token_program.dart';

abstract interface class AssociatedTokenAccountAddressDeriver {
  /// Derives the address without checking whether the account exists.
  Future<TokenAccountAddress> derive({
    required AccountAddress wallet,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
  });
}
