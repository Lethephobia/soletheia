import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../account/external_token_metadata_account.dart';
import '../../network/current_cluster.dart';
import '../../network/current_rpc_endpoint.dart';
import '../../nft/nft_account_display_info.dart';
import '../../token/mint_account.dart';
import '../../token/mint_display_info.dart';
import '../../wallet_account.dart';
import 'account_detail_view_state.dart';

part 'account_detail_view_model.g.dart';

@riverpod
class AccountDetailViewModel extends _$AccountDetailViewModel {
  // The provider family scopes this snapshot to one address. A new network
  // must not inherit it, even if its first lookup fails.
  (Cluster?, RpcEndpoint?)? _source;
  AccountDetailViewState? _previous;

  @override
  AccountDetailViewState build(String address) {
    final cluster = ref.watch(currentClusterProvider).value;
    final endpoint = ref.watch(currentRpcEndpointProvider).value;
    final source = (cluster, endpoint);
    if (source != _source) {
      _source = source;
      _previous = null;
    }

    final account = ref.watch(accountProvider(address));
    final next = _resolve(account);
    final previous = _previous;
    final AccountDetailViewState detail;
    switch (next.account) {
      case AsyncData():
        _previous = next;
        detail = next;
      case AsyncLoading() || AsyncError():
        if (previous == null) return next;
        detail = previous.copyWith(isRetrying: next.account.error is Exception);
    }
    if (detail.account.value case DataAccountVariant(
      value: TokenAccountVariant(:final value),
    )) {
      final current = ref.watch(currentWalletAccountAddressProvider);
      return detail.copyWith(
        isOwnedTokenAccount: value.owner == current.asData?.value,
        isTokenCloseAuthority:
            value.effectiveCloseAuthority == current.asData?.value,
      );
    }
    return detail;
  }

  AccountDetailViewState _resolve(AsyncValue<Account?> account) {
    // Keep enrichment subscriptions alive while the account stream reconnects.
    final decoded = _previous == null ? account.asData?.value : account.value;
    final MintAccountAddress mintAddress;
    switch (decoded) {
      case DataAccountVariant(value: MintAccountVariant(:final value)):
        mintAddress = value.address;
      case DataAccountVariant(value: TokenAccountVariant(:final value)):
        mintAddress = value.mint;
      case DataAccountVariant(value: MplCoreAssetAccountVariant(:final value)):
        return AccountDetailViewState(
          account: account,
          displayInfo: ref.watch(
            nftAccountDisplayInfoProvider(name: value.name, uri: value.uri),
          ),
        );
      case DataAccountVariant(value: OtherDataAccountVariant(:final value)):
        final metadata = ref.watch(externalTokenMetadataAccountProvider(value));
        if (account is! AsyncData) {
          return AccountDetailViewState(account: account);
        }
        return AccountDetailViewState(
          account: metadata.whenData(
            (result) => result == null
                ? decoded
                : Account.data(DataAccount.metadata(result)),
          ),
        );
      default:
        return AccountDetailViewState(account: account);
    }
    final result = ref.watch(mintAccountProvider(mintAddress));
    final previousMint = _previous?.mint;
    final mint = switch (result) {
      AsyncData(value: final snapshot?) => snapshot.mint,
      AsyncLoading() ||
      AsyncError() when previousMint?.address == mintAddress => previousMint,
      _ => _fallbackMint(decoded, mintAddress),
    };
    if (mint == null) return AccountDetailViewState(account: account);
    return AccountDetailViewState(
      account: account,
      mint: mint,
      isRetrying: result.error is Exception,
      displayInfo: ref.watch(
        mintDisplayInfoProvider(mintAddress, fallback: mint),
      ),
    );
  }

  MintAccount? _fallbackMint(Account account, MintAccountAddress address) {
    if (account case DataAccountVariant(
      value: MintAccountVariant(:final value),
    )) {
      return value;
    }
    final related = ref.watch(accountProvider(address.value.toBase58()));
    return switch (related.asData?.value) {
      DataAccountVariant(value: MintAccountVariant(:final value)) => value,
      _ => null,
    };
  }
}
