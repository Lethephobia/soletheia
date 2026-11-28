import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';

part 'receive_view_model.g.dart';

@riverpod
class ReceiveViewModel extends _$ReceiveViewModel {
  @override
  AsyncValue<String?> build() {
    return ref
        .watch(currentAccountAddressProvider)
        .whenData((address) => address?.toBase58());
  }

  Future<void> copyAddress(String displayedAddress) {
    return Clipboard.setData(ClipboardData(text: displayedAddress));
  }
}
