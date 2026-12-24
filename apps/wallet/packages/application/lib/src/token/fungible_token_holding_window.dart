import 'package:freezed_annotation/freezed_annotation.dart';

import 'fungible_token_holding.dart';
import 'mint_account_address.dart';

part 'fungible_token_holding_window.freezed.dart';

@freezed
sealed class FungibleTokenHoldingWindow with _$FungibleTokenHoldingWindow {
  static const pageSize = 20;

  const factory FungibleTokenHoldingWindow({
    required List<FungibleTokenHolding> entries,
    MintAccountAddress? nextCursor,
    @Default(false) bool isLoadingMore,
    @Default(1) int pageCount,
    @Default({}) Set<MintAccountAddress> inspected,
  }) = _FungibleTokenHoldingWindow;
}
