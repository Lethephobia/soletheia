import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/mint_account_address.dart';
import '../token/token_description.dart';
import '../token/token_image_uri.dart';
import '../token/token_metadata_uri.dart';
import '../token/token_name.dart';
import '../token/token_symbol.dart';
import 'nft_asset_id.dart';
import 'nft_standard.dart';

part 'nft.freezed.dart';

@freezed
sealed class Nft with _$Nft {
  const Nft._();

  const factory Nft({
    required NftAssetId id,
    required NftStandard standard,
    TokenName? name,
    TokenSymbol? symbol,
    TokenDescription? description,
    TokenMetadataUri? metadataUri,
    TokenImageUri? imageUri,
  }) = _Nft;

  /// The SPL mint for matching this asset to a token holding, when applicable.
  MintAccountAddress? get mintAddress {
    return switch (standard) {
      TokenMetadataNftStandard() ||
      Token2022NftStandard() => MintAccountAddress(id.value),
      CoreNftStandard() || BubblegumNftStandard() => null,
    };
  }
}
