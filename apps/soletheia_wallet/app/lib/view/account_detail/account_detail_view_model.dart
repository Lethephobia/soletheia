import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../token/mint_account.dart';
import 'account_detail_view_state.dart';

part 'account_detail_view_model.g.dart';

@riverpod
class AccountDetailViewModel extends _$AccountDetailViewModel {
  @override
  AccountDetailViewState build(String address) {
    final account = ref.watch(accountProvider(address));
    final MintAccount? mint;
    switch (account.asData?.value) {
      case MintAccountVariant(:final value):
        mint =
            ref.watch(mintAccountProvider(value.address)).asData?.value ??
            value;
      case TokenAccountVariant(:final value):
        final related = ref
            .watch(accountProvider(value.mint.value.toBase58()))
            .asData
            ?.value;
        mint = related is MintAccountVariant ? related.value : null;
      default:
        mint = null;
    }
    return AccountDetailViewState(account: account, mint: mint);
  }

  void retry() => ref.invalidate(accountProvider(address));
}
