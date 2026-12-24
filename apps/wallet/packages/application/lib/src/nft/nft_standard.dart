import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/mint_account.dart';
import '../token/token_account.dart';
import 'nft_compression.dart';
import 'nft_core_info.dart';
import 'nft_creator.dart';
import 'nft_leaf_id.dart';
import 'nft_properties.dart';
import 'nft_supply.dart';
import 'nft_token_info.dart';
import 'token_metadata_nft_kind.dart';

part 'nft_standard.freezed.dart';

@freezed
sealed class NftStandard with _$NftStandard {
  static final coreProgram = AccountAddress.fromBase58(
    'CoREENxT6tW1HoK8ypY1SxRMZTcVPm7R94rH4PZNhX7d',
  );

  /// [tokenStandard] is absent when the asset's Token Metadata subtype is unknown.
  const factory NftStandard.tokenMetadata({
    TokenMetadataNftKind? tokenStandard,
    NftSupply? supply,
    NftTokenInfo? tokenInfo,
    NftProperties? mintExtensions,
    TokenAccount? tokenAccount,
    MintAccount? mintAccount,
  }) = TokenMetadataNftStandard;

  /// A fixed-supply, indivisible Token-2022 NFT identified from its mint.
  const factory NftStandard.token2022({
    required MintAccount mintAccount,
    required TokenAccount tokenAccount,
  }) = Token2022NftStandard;

  const factory NftStandard.core({
    NftCompression? compression,
    NftCoreInfo? mplCoreInfo,
    NftProperties? plugins,
    @Default([]) List<NftProperties> externalPlugins,
    @Default([]) List<NftProperties> unknownPlugins,
    @Default([]) List<NftProperties> unknownExternalPlugins,
    bool? isAgent,
    AccountAddress? agentToken,
    AccountAddress? assetSigner,
  }) = CoreNftStandard;

  const factory NftStandard.bubblegum({
    required AccountAddress tree,
    required NftLeafId leafId,
    required NftCompression compression,
    List<NftCreator>? creatorsRaw,
  }) = BubblegumNftStandard;
}
