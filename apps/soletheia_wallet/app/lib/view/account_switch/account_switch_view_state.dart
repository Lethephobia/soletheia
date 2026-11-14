import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_switch_status.dart';

part 'account_switch_view_state.freezed.dart';

@freezed
abstract class AccountSwitchViewState with _$AccountSwitchViewState {
  const factory AccountSwitchViewState({
    required AsyncValue<List<Account>> accounts,
    required AccountAddress? currentAddress,
    @Default(AccountSwitchStatus.idle) AccountSwitchStatus status,
  }) = _AccountSwitchViewState;
}
