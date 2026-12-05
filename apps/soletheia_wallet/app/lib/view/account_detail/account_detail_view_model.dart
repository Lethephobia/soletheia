import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../account/external_token_metadata_account.dart';
import '../../network/current_cluster.dart';
import '../../token/mint_account.dart';
import '../../token/token_display_info_query.dart';
import '../../token/token_display_infos.dart';
import 'account_detail_view_state.dart';

part 'account_detail_view_model.g.dart';

@riverpod
class AccountDetailViewModel extends _$AccountDetailViewModel {
  @override
  AccountDetailViewState build(String address) {
    final account = ref.watch(accountProvider(address));
    final decoded = account.asData?.value;
    final MintAccount? mint;
    switch (decoded) {
      case DataAccountVariant(value: MintAccountVariant(:final value)):
        mint =
            ref.watch(mintAccountProvider(value.address)).asData?.value ??
            value;
      case DataAccountVariant(value: TokenAccountVariant(:final value)):
        final resolved = ref
            .watch(mintAccountProvider(value.mint))
            .asData
            ?.value;
        if (resolved != null) {
          mint = resolved;
        } else {
          final related = ref
              .watch(accountProvider(value.mint.value.toBase58()))
              .asData
              ?.value;
          mint = switch (related) {
            DataAccountVariant(value: MintAccountVariant(:final value)) =>
              value,
            _ => null,
          };
        }
      case DataAccountVariant(value: OtherDataAccountVariant(:final value)):
        final metadata = ref.watch(externalTokenMetadataAccountProvider(value));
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
    if (mint == null) return AccountDetailViewState(account: account);
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final info = ref
        .watch(
          tokenDisplayInfosProvider(TokenDisplayInfoQuery(cluster, {mint})),
        )
        .value?[mint.address];
    final inline = mint.extensionOf(MintExtensionType.tokenMetadata)?.value;
    return AccountDetailViewState(
      account: account,
      mint: mint,
      displayInfo: TokenDisplayInfo(
        name:
            info?.name ??
            mint.metadata?.name ??
            (inline is MintExtensionTokenMetadata ? inline.name : null),
        symbol:
            info?.symbol ??
            mint.metadata?.symbol ??
            (inline is MintExtensionTokenMetadata ? inline.symbol : null),
        image: info?.image,
      ),
    );
  }

  void retry() {
    final current = ref.read(accountProvider(address)).asData?.value;
    if (current case DataAccountVariant(
      value: OtherDataAccountVariant(:final value),
    )) {
      ref.invalidate(externalTokenMetadataAccountProvider(value));
    } else {
      ref.invalidate(accountProvider(address));
    }
  }
}
