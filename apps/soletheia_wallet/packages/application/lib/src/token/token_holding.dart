import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account.dart';
import 'token_account.dart';
import 'token_amount.dart';

part 'token_holding.freezed.dart';

@freezed
sealed class TokenHolding with _$TokenHolding {
  const factory TokenHolding({
    required MintAccount mintAccount,
    required List<TokenAccount> accounts,
  }) = _TokenHolding;

  const TokenHolding._();

  TokenAmount get totalAmount {
    return TokenAmount(
      accounts.fold(BigInt.zero, (sum, account) => sum + account.amount.value),
    );
  }
}
