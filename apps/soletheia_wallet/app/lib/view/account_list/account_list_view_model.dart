import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import 'account_list_entry.dart';
import 'account_list_view_state.dart';

part 'account_list_view_model.g.dart';

@riverpod
AccountListViewState accountListViewModel(Ref ref) {
  return AccountListViewState(
    entries: ref.watch(accountsProvider).whenData(AccountListEntry.group),
  );
}
