import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_detail_view_state.freezed.dart';

@freezed
abstract class AccountDetailViewState with _$AccountDetailViewState {
  const factory AccountDetailViewState({
    required AsyncValue<Account?> account,
    @Default(false) bool isRetrying,
    @Default(false) bool isOwnedTokenAccount,
    @Default(false) bool isTokenCloseAuthority,
    MintAccount? mint,
    @Default(TokenDisplayInfo()) TokenDisplayInfo displayInfo,
  }) = _AccountDetailViewState;
}
