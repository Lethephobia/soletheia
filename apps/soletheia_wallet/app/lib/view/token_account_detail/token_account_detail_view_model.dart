import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token_holding_detail/token_holding_detail_view_model.dart';

part 'token_account_detail_view_model.g.dart';

@riverpod
TokenAccount? tokenAccountDetailViewModel(
  Ref ref,
  String mint,
  String address,
) {
  final detail = ref.watch(tokenHoldingDetailViewModelProvider(mint));
  return detail?.holding.accounts
      .where((account) => account.address.value.toBase58() == address)
      .firstOrNull;
}
