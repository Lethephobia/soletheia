import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_description.dart';
import '../token/token_image_uri.dart';
import '../token/token_symbol.dart';
import 'nft_collection_name.dart';

part 'nft_collection.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCollection with _$NftCollection {
  const factory NftCollection({
    required AccountAddress address,
    NftCollectionName? name,
    TokenSymbol? symbol,
    TokenDescription? description,
    TokenImageUri? image,
  }) = _NftCollection;
}
