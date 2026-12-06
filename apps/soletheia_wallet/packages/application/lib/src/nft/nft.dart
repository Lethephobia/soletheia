import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../network/slot.dart';
import '../token/mint_account_address.dart';
import '../token/token_animation_uri.dart';
import '../token/token_description.dart';
import '../token/token_external_uri.dart';
import '../token/token_image_uri.dart';
import '../token/token_metadata_attribute.dart';
import '../token/token_metadata_uri.dart';
import '../token/token_name.dart';
import '../token/token_symbol.dart';
import 'nft_asset_id.dart';
import 'nft_authority.dart';
import 'nft_collection.dart';
import 'nft_creator.dart';
import 'nft_file.dart';
import 'nft_group_key.dart';
import 'nft_grouping.dart';
import 'nft_inscription.dart';
import 'nft_interface.dart';
import 'nft_ownership.dart';
import 'nft_properties.dart';
import 'nft_royalty.dart';
import 'nft_spl20.dart';
import 'nft_standard.dart';
import 'nft_uses.dart';

part 'nft.freezed.dart';

@freezed
sealed class Nft with _$Nft {
  const Nft._();

  const factory Nft({
    required NftAssetId id,
    required NftStandard standard,
    required NftOwnership ownership,
    NftInterface? interface,
    TokenMetadataUri? schema,
    TokenName? name,
    TokenSymbol? symbol,
    TokenDescription? description,
    TokenMetadataUri? uri,
    TokenImageUri? image,
    TokenAnimationUri? animationUrl,
    TokenExternalUri? externalUrl,
    @Default([]) List<TokenMetadataAttribute> attributes,
    @Default([]) List<NftFile> files,
    @Default([]) List<NftGrouping> grouping,
    @Default([]) List<NftAuthority> authorities,
    @Default([]) List<NftCreator> creators,
    NftRoyalty? royalty,
    NftUses? uses,
    bool? mutable,
    bool? burnt,
    NftInscription? inscription,
    NftSpl20? spl20,
    Slot? lastIndexedSlot,
    NftProperties? assetData,
  }) = _Nft;

  AccountAddress get owner => ownership.owner;

  /// The program owning the asset account or mint. Compressed assets are leaves.
  AccountAddress? get ownerProgram {
    return switch (standard) {
      CoreNftStandard() => NftStandard.coreProgram,
      BubblegumNftStandard() => null,
      Token2022NftStandard(:final mintAccount) => mintAccount.ownerProgram,
      TokenMetadataNftStandard(
        :final mintAccount,
        :final tokenAccount,
        :final tokenInfo,
      ) =>
        mintAccount?.ownerProgram ??
            tokenAccount?.ownerProgram ??
            tokenInfo?.tokenProgram,
    };
  }

  NftCollection? get collection {
    for (final group in grouping) {
      if (group.groupKey == NftGroupKey.collection &&
          group.verified != false &&
          group.collectionMetadata != null) {
        return group.collectionMetadata;
      }
    }
    return null;
  }

  /// The SPL mint for matching this asset to a token holding, when applicable.
  MintAccountAddress? get mintAddress {
    return switch (standard) {
      TokenMetadataNftStandard() => MintAccountAddress(id.value),
      Token2022NftStandard(:final mintAccount) => mintAccount.address,
      CoreNftStandard() || BubblegumNftStandard() => null,
    };
  }
}
