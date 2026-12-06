import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'nft_collection.dart';
import 'nft_group_key.dart';

part 'nft_grouping.freezed.dart';

@Freezed(copyWith: false)
sealed class NftGrouping with _$NftGrouping {
  const factory NftGrouping({
    required NftGroupKey groupKey,
    AccountAddress? groupValue,
    bool? verified,
    NftCollection? collectionMetadata,
  }) = _NftGrouping;
}
