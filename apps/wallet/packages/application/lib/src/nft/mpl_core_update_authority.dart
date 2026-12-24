import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'mpl_core_update_authority.freezed.dart';

@Freezed(copyWith: false)
sealed class MplCoreUpdateAuthority with _$MplCoreUpdateAuthority {
  const factory MplCoreUpdateAuthority.none() = MplCoreUpdateAuthorityNone;

  const factory MplCoreUpdateAuthority.address(AccountAddress value) =
      MplCoreUpdateAuthorityAddress;

  const factory MplCoreUpdateAuthority.collection(AccountAddress value) =
      MplCoreUpdateAuthorityCollection;
}
