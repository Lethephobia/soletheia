import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account_address.dart';

part 'fungible_token_holding_request.freezed.dart';

@freezed
sealed class FungibleTokenHoldingRequest with _$FungibleTokenHoldingRequest {
  const factory FungibleTokenHoldingRequest.after(MintAccountAddress cursor) =
      MoreFungibleTokenHoldings;

  const factory FungibleTokenHoldingRequest.include(MintAccountAddress mint) =
      IncludeFungibleTokenHolding;
}
