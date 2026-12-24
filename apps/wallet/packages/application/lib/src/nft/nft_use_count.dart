import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_use_count.freezed.dart';

@Freezed(copyWith: false)
sealed class NftUseCount with _$NftUseCount {
  const factory NftUseCount(int value) = _NftUseCount;
}
