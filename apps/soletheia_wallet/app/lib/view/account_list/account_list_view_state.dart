import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_list_entry.dart';

part 'account_list_view_state.freezed.dart';

@freezed
abstract class AccountListViewState with _$AccountListViewState {
  const factory AccountListViewState({
    required AsyncValue<List<AccountListEntry>> entries,
  }) = _AccountListViewState;
}
