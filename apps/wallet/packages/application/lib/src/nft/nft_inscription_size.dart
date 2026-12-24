import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_inscription_size.freezed.dart';

/// Size of the inscription in bytes.
@Freezed(copyWith: false)
sealed class NftInscriptionSize with _$NftInscriptionSize {
  const factory NftInscriptionSize(int value) = _NftInscriptionSize;
}
