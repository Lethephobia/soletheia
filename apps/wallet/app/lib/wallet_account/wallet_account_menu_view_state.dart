import 'package:application/account.dart';
import 'package:application/mnemonic.dart';
import 'package:application/network.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'wallet_account_menu_view_state.freezed.dart';

@freezed
abstract class WalletAccountMenuViewState with _$WalletAccountMenuViewState {
  const factory WalletAccountMenuViewState({
    required AccountAddress? address,
    required Cluster? cluster,
    required MnemonicId? mnemonicId,
  }) = _WalletAccountMenuViewState;
}
