import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_list_entry.dart';
import 'account_switch_status.dart';

part 'account_list_view_state.freezed.dart';

@freezed
abstract class AccountListViewState with _$AccountListViewState {
  const factory AccountListViewState({
    @Default(AccountSwitchStatus.idle) AccountSwitchStatus status,
    required AccountAddress? selectedAddress,
    required AsyncValue<List<AccountListEntry>> entries,
  }) = _AccountListViewState;
}
