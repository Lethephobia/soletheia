import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../program/program_display_info.dart';
import '../token/mint_display_info.dart';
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
    token: switch (account) {
      DataAccountVariant(value: MintAccountVariant(:final value)) => ref.watch(
        mintDisplayInfoProvider(value.address, fallback: value),
      ),
      DataAccountVariant(value: TokenAccountVariant(:final value)) => ref.watch(
        mintDisplayInfoProvider(value.mint),
      ),
      _ => null,
    },
    isNotFound: result.hasValue && !result.isReloading && account == null,
    isRetrying:
        !result.hasValue &&
        result is AsyncError &&
        !result.isLoading &&
        result.error is AccountReaderException,
  );
}
