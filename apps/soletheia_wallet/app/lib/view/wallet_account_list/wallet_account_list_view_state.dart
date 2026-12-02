import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'wallet_account_list_entry.dart';
import 'wallet_account_switch_status.dart';

part 'wallet_account_list_view_state.freezed.dart';

@freezed
abstract class WalletAccountListViewState with _$WalletAccountListViewState {
  const factory WalletAccountListViewState({
    @Default(WalletAccountSwitchStatus.idle) WalletAccountSwitchStatus status,
    required AccountAddress? selectedAddress,
    required AsyncValue<List<WalletAccountListEntry>> entries,
  }) = _WalletAccountListViewState;
}
