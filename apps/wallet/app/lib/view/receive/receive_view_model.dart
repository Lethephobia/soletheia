import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../token/mint_display_info.dart';
import '../../wallet_account.dart';

part 'receive_view_model.g.dart';

@riverpod
class ReceiveViewModel extends _$ReceiveViewModel {
  @override
  AsyncValue<({String address, TokenDisplayInfo? token})?> build(
    String? tokenAccount,
  ) {
    final current = ref.watch(currentWalletAccountAddressProvider);
    if (tokenAccount == null) {
      return current.whenData((address) {
        if (address == null) return null;
        return (address: address.toBase58(), token: null);
      });
    }
    final address = AccountAddress.tryParse(tokenAccount);
    if (address == null) return const AsyncData(null);
    return ref.watch(accountProvider(tokenAccount)).whenData((account) {
      if (account case DataAccountVariant(
        value: TokenAccountVariant(:final value),
      )) {
        if (value.address.value == address &&
            value.owner == current.asData?.value) {
          return (
            address: address.toBase58(),
            token: ref.watch(mintDisplayInfoProvider(value.mint)),
          );
        }
      }
      return null;
    });
  }

  Future<void> copyAddress(String displayedAddress) {
    return Clipboard.setData(ClipboardData(text: displayedAddress));
  }
}
