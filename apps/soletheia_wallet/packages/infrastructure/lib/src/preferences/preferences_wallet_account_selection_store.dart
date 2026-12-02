import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesWalletAccountSelectionStore
    implements WalletAccountSelectionStore {
  const PreferencesWalletAccountSelectionStore(this._preferences);

  static const _key = 'selectedAccountAddress';
  final SharedPreferencesAsync _preferences;

  @override
  Future<AccountAddress?> read() async {
    final encoded = await _preferences.getString(_key);
    if (encoded == null) return null;
    try {
      final bytes = base64Decode(encoded);
      if (bytes.length == AccountAddress.byteLength) {
        return AccountAddress(bytes);
      }
    } on FormatException {
      // Discard an unreadable selection so restoration can choose a stored account.
    }
    await _preferences.remove(_key);
    return null;
  }

  @override
  Future<void> write(AccountAddress? address) {
    if (address == null) return _preferences.remove(_key);
    return _preferences.setString(_key, base64Encode(address.bytes));
  }
}
