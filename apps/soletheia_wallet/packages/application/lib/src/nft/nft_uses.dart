import 'package:freezed_annotation/freezed_annotation.dart';

import 'nft_use_count.dart';
import 'nft_use_method.dart';

part 'nft_uses.freezed.dart';

@Freezed(copyWith: false)
sealed class NftUses with _$NftUses {
  const factory NftUses({
    NftUseMethod? useMethod,
    NftUseCount? remaining,
    NftUseCount? total,
  }) = _NftUses;
}
