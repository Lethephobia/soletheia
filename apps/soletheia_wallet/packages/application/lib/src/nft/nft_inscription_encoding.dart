import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_inscription_encoding.freezed.dart';

@Freezed(copyWith: false)
sealed class NftInscriptionEncoding with _$NftInscriptionEncoding {
  const factory NftInscriptionEncoding(String value) = _NftInscriptionEncoding;
}
