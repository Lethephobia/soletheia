import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import 'lamports.dart';
import 'mint_account.dart';
import 'mint_account_address.dart';
import 'mint_extension_type.dart';
import 'mint_extension_value.dart';
import 'token_account_address.dart';
import 'token_amount.dart';
import 'token_program.dart';

part 'token_account.freezed.dart';

@freezed
sealed class TokenAccount extends AccountPayload with _$TokenAccount {
  const TokenAccount._();

  const factory TokenAccount({
    required Lamports lamports,
    required AccountData data,
    required TokenAccountAddress address,
    required AccountAddress owner,
    required TokenProgram program,
    required MintAccountAddress mint,
    required TokenAmount amount,
    required TokenAmount delegatedAmount,
    required bool isAssociated,
    @Default(false) bool frozen,
    AccountAddress? delegate,

    /// Rent-exempt reserve for wrapped SOL, or null for non-native tokens.
    Lamports? isNative,
    AccountAddress? closeAuthority,
  }) = _TokenAccount;

  AccountAddress get effectiveCloseAuthority => closeAuthority ?? owner;

  bool get canCloseWithCurrentAmount {
    return isNative != null || amount.value == BigInt.zero;
  }

  bool _canSpend(MintAccount mintAccount) {
    final pausable = mintAccount.extensionOf(MintExtensionType.pausable);
    return !frozen &&
        isNative == null &&
        mintAccount.address == mint &&
        mintAccount.program == program &&
        switch (pausable?.value) {
          MintExtensionPausable(:final paused) => !paused,
          _ => pausable == null,
        };
  }

  bool canTransferBeforeClose(MintAccount? mintAccount) {
    return mintAccount != null &&
        effectiveCloseAuthority == owner &&
        _canSpend(mintAccount) &&
        mintAccount.extensionOf(MintExtensionType.nonTransferable) == null;
  }

  bool canBurnBeforeClose(MintAccount? mintAccount) {
    return effectiveCloseAuthority == owner && canBurn(mintAccount);
  }

  bool canBurn(MintAccount? mintAccount) {
    if (mintAccount == null || !_canSpend(mintAccount)) return false;
    final permission = mintAccount.extensionOf(
      MintExtensionType.permissionedBurn,
    );
    return switch (permission?.value) {
      MintExtensionPermissionedBurn(:final authority) => authority == null,
      _ => permission == null,
    };
  }

  @override
  AccountAddress get accountAddress => address.value;

  @override
  AccountAddress get ownerProgram => program.address;
}
