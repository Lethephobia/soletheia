import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account_list/account_list_view_model.dart';

part 'private_key_account_list_view_model.g.dart';

@riverpod
AsyncValue<List<Account>?> privateKeyAccountListViewModel(Ref ref) {
  final entries = ref.watch(
    accountListViewModelProvider.select((state) => state.entries),
  );
  return entries.whenData((groups) {
    return groups
        .where((group) => group.mnemonicId == null)
        .firstOrNull
        ?.accounts;
  });
}
