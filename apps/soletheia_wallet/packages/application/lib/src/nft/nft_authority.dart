import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'nft_authority_scope.dart';

part 'nft_authority.freezed.dart';

@Freezed(copyWith: false)
sealed class NftAuthority with _$NftAuthority {
  const factory NftAuthority({
    required AccountAddress address,
    @Default([]) List<NftAuthorityScope> scopes,
  }) = _NftAuthority;
}
