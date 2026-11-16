import 'package:freezed_annotation/freezed_annotation.dart';

import 'lamports.dart';
import 'mint_balance.dart';

part 'token_balances.freezed.dart';

@freezed
sealed class TokenBalances with _$TokenBalances {
  const factory TokenBalances({
    required Lamports lamports,
    required List<MintBalance> tokens,
  }) = _TokenBalances;
}
