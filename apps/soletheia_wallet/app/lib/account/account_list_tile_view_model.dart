import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../program/program_display_info.dart';
import 'account.dart';
import 'account_list_tile_view_state.dart';

part 'account_list_tile_view_model.g.dart';

@riverpod
AccountListTileViewState accountListTileViewModel(Ref ref, String address) {
  final result = ref.watch(accountProvider(address));
  final account = result.isReloading ? null : result.value;
  return AccountListTileViewState(
    account: account,
    program: account is ProgramAccountVariant
        ? ref.watch(programDisplayInfoProvider(address))
        : null,
    isNotFound: result is AsyncData && account == null,
    isRetrying: switch (result) {
      AsyncError(:final error) => error is Exception,
      AsyncLoading() || AsyncData() => false,
    },
  );
}
