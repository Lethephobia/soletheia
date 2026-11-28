import 'package:application/mnemonic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../mnemonic.dart';
import '../account_list/account_list_entry.dart';
import '../account_list/account_list_view_model.dart';

part 'mnemonic_account_list_view_model.g.dart';

@riverpod
class MnemonicAccountListViewModel extends _$MnemonicAccountListViewModel {
  @override
  AsyncValue<AccountListEntry?> build(String mnemonicId) {
    final entries = ref.watch(
      accountListViewModelProvider.select((state) => state.entries),
    );
    return entries.whenData((groups) {
      return groups
          .where((entry) => entry.encodedMnemonicId == mnemonicId)
          .firstOrNull;
    });
  }

  Future<Mnemonic> exportMnemonic(MnemonicId id) {
    return ref.read(mnemonicExporterProvider).export(id);
  }
}
