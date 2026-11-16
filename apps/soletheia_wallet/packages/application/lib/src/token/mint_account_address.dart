import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'mint_account_address.freezed.dart';

@Freezed(copyWith: false)
sealed class MintAccountAddress with _$MintAccountAddress {
  const factory MintAccountAddress(AccountAddress value) = _MintAccountAddress;
}
