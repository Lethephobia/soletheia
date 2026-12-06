import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_edition_nonce.freezed.dart';

@Freezed(copyWith: false)
sealed class NftEditionNonce with _$NftEditionNonce {
  const factory NftEditionNonce(int value) = _NftEditionNonce;
}
