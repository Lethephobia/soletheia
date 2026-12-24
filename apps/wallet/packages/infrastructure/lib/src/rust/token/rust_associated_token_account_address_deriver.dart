import 'package:application/account.dart';
import 'package:application/token.dart';

import '../../rust_bridge/api/token/derive_associated_token_account_address.dart'
    as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/token/mint_account_address.dart' as rust;
import '../../rust_bridge/application/token/token_program.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustAssociatedTokenAccountAddressDeriver
    implements AssociatedTokenAccountAddressDeriver {
  const RustAssociatedTokenAccountAddressDeriver();

  @override
  Future<TokenAccountAddress> derive({
    required AccountAddress wallet,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
  }) async {
    try {
      final address = rust.deriveAssociatedTokenAccountAddress(
        wallet: rust.AccountAddress(value: rust.U8Array32(wallet.bytes)),
        mint: rust.MintAccountAddress(
          value: rust.AccountAddress(value: rust.U8Array32(mint.value.bytes)),
        ),
        tokenProgram: switch (tokenProgram) {
          TokenProgram.original => rust.TokenProgram.original,
          TokenProgram.token2022 => rust.TokenProgram.token2022,
        },
      );
      return TokenAccountAddress(AccountAddress(address.value.value.inner));
    } on Exception catch (error) {
      throw AssociatedTokenAccountAddressDerivationFailed(error);
    }
  }
}
