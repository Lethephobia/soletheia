import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'token_metadata_nft_kind.dart';

part 'nft_standard.freezed.dart';

@freezed
sealed class NftStandard with _$NftStandard {
  /// [tokenStandard] is absent when the asset's Token Metadata subtype is unknown.
  const factory NftStandard.tokenMetadata({
    TokenMetadataNftKind? tokenStandard,
  }) = TokenMetadataNftStandard;

  /// A fixed-supply, indivisible Token-2022 NFT identified from its mint.
  const factory NftStandard.token2022() = Token2022NftStandard;

  const factory NftStandard.core() = CoreNftStandard;

  const factory NftStandard.bubblegum({
    required AccountAddress tree,
    required int leafId,
  }) = BubblegumNftStandard;
}
