import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'nft_ownership_model.dart';

part 'nft_ownership.freezed.dart';

@Freezed(copyWith: false)
sealed class NftOwnership with _$NftOwnership {
  const factory NftOwnership({
    required AccountAddress owner,
    NftOwnershipModel? ownershipModel,
    bool? frozen,
    bool? nonTransferable,
    bool? delegated,
    AccountAddress? delegate,
  }) = _NftOwnership;
}
