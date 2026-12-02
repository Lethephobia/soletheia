import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'mnemonic_derivation.dart';

part 'wallet_account.freezed.dart';

/// A wallet account and the information used to locate its keys.
@freezed
sealed class WalletAccount with _$WalletAccount {
  const factory WalletAccount({
    required AccountAddress address,
    MnemonicDerivation? mnemonicDerivation,
  }) = _WalletAccount;
}
