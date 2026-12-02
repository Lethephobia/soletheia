import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../mnemonic/mnemonic_id.dart';

part 'mnemonic_wallet_account.freezed.dart';

@Freezed(copyWith: false)
sealed class MnemonicWalletAccount with _$MnemonicWalletAccount {
  const factory MnemonicWalletAccount({
    required AccountAddress address,
    required MnemonicId mnemonicId,
  }) = _MnemonicWalletAccount;
}
