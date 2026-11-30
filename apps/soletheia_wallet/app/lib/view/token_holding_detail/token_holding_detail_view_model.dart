import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token_list/token_list_view_model.dart';

part 'token_holding_detail_view_model.g.dart';

@riverpod
({FungibleTokenHolding holding, TokenDisplayInfo info})?
tokenHoldingDetailViewModel(Ref ref, String mint) {
  final balances = ref.watch(tokenListViewModelProvider).value;
  final holding = balances?.holdingFor(mint);
  if (balances == null || holding == null) return null;
  return (
    holding: holding,
    info: balances.displayInfos[holding.mintAccount.address]!,
  );
}
