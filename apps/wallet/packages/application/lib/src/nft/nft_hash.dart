import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_hash.freezed.dart';

@Freezed(copyWith: false)
sealed class NftHash with _$NftHash {
  const factory NftHash(String value) = _NftHash;
}
