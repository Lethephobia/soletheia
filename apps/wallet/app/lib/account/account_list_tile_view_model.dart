import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../nft/nft_account_display_info.dart';
import '../program/program_display_info.dart';
import '../token/mint_account.dart';
import '../token/mint_display_info.dart';
import 'account.dart';
import 'account_list_tile_view_state.dart';

part 'account_list_tile_view_model.g.dart';

@riverpod
AccountListTileViewState accountListTileViewModel(Ref ref, String address) {
  final result = ref.watch(accountProvider(address));
  final account = result.isReloading ? null : result.value;
  final (mintAddress, fallback) = switch (account) {
    DataAccountVariant(value: MintAccountVariant(:final value)) => (
      value.address,
      value,
    ),
    DataAccountVariant(value: TokenAccountVariant(:final value)) => (
      value.mint,
      null,
    ),
    _ => (null, null),
  };
  final resultMint = mintAddress == null
      ? null
      : ref.watch(mintAccountProvider(mintAddress));
  final mint = resultMint == null || resultMint.isReloading
      ? fallback
      : resultMint.value?.mint ?? fallback;
  return AccountListTileViewState(
    mint: mint,
    account: account,
    program: account is ProgramAccountVariant
        ? ref.watch(programDisplayInfoProvider(address))
        : null,
    token: switch (account) {
      DataAccountVariant(value: MplCoreAssetAccountVariant(:final value)) =>
        ref.watch(
          nftAccountDisplayInfoProvider(name: value.name, uri: value.uri),
        ),
      _ when mintAddress != null => ref.watch(
        mintDisplayInfoProvider(mintAddress, fallback: fallback),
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
