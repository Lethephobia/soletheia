import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'mint_account_address.freezed.dart';

@Freezed(copyWith: false)
sealed class MintAccountAddress with _$MintAccountAddress {
  const MintAccountAddress._();

  const factory MintAccountAddress(AccountAddress value) = _MintAccountAddress;

  static final _nativeMints = {
    AccountAddress.fromBase58('So11111111111111111111111111111111111111112'),
    AccountAddress.fromBase58('9pan9bMn5HatX4EJdBwg9VgCa7Uz5HL8N1m5D3NdXejP'),
  };

  bool get isNative => _nativeMints.contains(value);
}
