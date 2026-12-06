import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'nft_creator_share.dart';

part 'nft_creator.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCreator with _$NftCreator {
  const factory NftCreator({
    required AccountAddress address,
    NftCreatorShare? share,
    bool? verified,
  }) = _NftCreator;
}
