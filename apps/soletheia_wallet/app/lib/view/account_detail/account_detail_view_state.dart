import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_detail_view_state.freezed.dart';

@freezed
abstract class AccountDetailViewState with _$AccountDetailViewState {
  const AccountDetailViewState._();

  const factory AccountDetailViewState({
    required AsyncValue<Account?> account,
    MintAccount? mint,
  }) = _AccountDetailViewState;

  TokenSymbol? get symbol {
    final inline = mint?.extensionOf(MintExtensionType.tokenMetadata)?.value;
    return mint?.metadata?.symbol ??
        (inline is MintExtensionTokenMetadata ? inline.symbol : null);
  }
}
