import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_group_key.freezed.dart';

@Freezed(copyWith: false)
sealed class NftGroupKey with _$NftGroupKey {
  static const collection = NftGroupKey('collection');
  static const group = NftGroupKey('group');

  const factory NftGroupKey(String value) = _NftGroupKey;
}
