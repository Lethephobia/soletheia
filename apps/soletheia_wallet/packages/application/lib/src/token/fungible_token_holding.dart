import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account.dart';
import 'token_account.dart';
import 'token_amount.dart';

part 'fungible_token_holding.freezed.dart';

@freezed
sealed class FungibleTokenHolding with _$FungibleTokenHolding {
  const factory FungibleTokenHolding({
    required MintAccount mintAccount,
    required List<TokenAccount> accounts,
  }) = _FungibleTokenHolding;

  const FungibleTokenHolding._();

  TokenAmount get totalAmount {
    return TokenAmount(
      accounts.fold(BigInt.zero, (sum, account) => sum + account.amount.value),
    );
  }
}
