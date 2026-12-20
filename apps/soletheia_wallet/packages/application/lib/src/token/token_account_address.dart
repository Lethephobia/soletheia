import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'token_account_address.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenAccountAddress with _$TokenAccountAddress {
  const factory TokenAccountAddress(AccountAddress value) =
      _TokenAccountAddress;
}
