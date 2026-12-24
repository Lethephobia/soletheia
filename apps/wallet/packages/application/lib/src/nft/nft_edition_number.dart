import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_edition_number.freezed.dart';

@Freezed(copyWith: false)
sealed class NftEditionNumber with _$NftEditionNumber {
  const factory NftEditionNumber(int value) = _NftEditionNumber;
}
