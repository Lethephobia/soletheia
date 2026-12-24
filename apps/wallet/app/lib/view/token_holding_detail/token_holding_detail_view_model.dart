import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token_list/token_list_view_model.dart';

part 'token_holding_detail_view_model.g.dart';

@riverpod
({FungibleTokenHolding holding, TokenDisplayInfo info})?
tokenHoldingDetailViewModel(Ref ref, String mint, {AccountAddress? owner}) {
  final balances = ref.watch(tokenListViewModelProvider(owner: owner)).value;
  final holding = balances?.holdingFor(mint);
  if (balances == null) return null;
  if (holding == null) {
    final address = AccountAddress.tryParse(mint);
    if (address != null && balances.needsMint(mint)) {
      ref
          .read(tokenListViewModelProvider(owner: owner).notifier)
          .include(MintAccountAddress(address));
    }
    return null;
  }
  final accounts = holding.accounts.toList()
    ..sort((a, b) {
      if (a.isAssociated != b.isAssociated) return a.isAssociated ? -1 : 1;
      return a.address.value.toBase58().compareTo(b.address.value.toBase58());
    });
  return (
    holding: holding.copyWith(accounts: accounts),
    info: balances.displayInfos[holding.mintAccount.address]!,
  );
}
