import 'package:application/token.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_list_view_state.freezed.dart';

@freezed
abstract class TokenListViewState with _$TokenListViewState {
  const TokenListViewState._();
  const factory TokenListViewState({
    required Lamports lamports,
    required List<FungibleTokenHolding> tokens,
    required Map<MintAccountAddress, TokenDisplayInfo> displayInfos,
    required bool hasRefreshError,
  }) = _TokenListViewState;

  FungibleTokenHolding? holdingFor(String? mint) {
    if (mint == null) return null;
    return tokens
        .where((token) => token.mintAccount.address.value.toBase58() == mint)
        .firstOrNull;
  }
}
