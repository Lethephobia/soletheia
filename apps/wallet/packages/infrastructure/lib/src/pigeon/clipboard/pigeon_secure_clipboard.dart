import 'package:application/clipboard.dart';

import '../../pigeon_bridge/clipboard/secure_clipboard_api.dart';

final class PigeonSecureClipboard implements SecureClipboard {
  PigeonSecureClipboard() : _api = SecureClipboardApi();

  final SecureClipboardApi _api;

  @override
  Future<void> copy(String text, {required Duration expiresIn}) async {
    final milliseconds = expiresIn.inMilliseconds;
    if (milliseconds < 1) {
      throw ArgumentError.value(
        expiresIn,
        'expiresIn',
        'Must be at least one millisecond.',
      );
    }
    await _api.copy(text, milliseconds);
  }
}
