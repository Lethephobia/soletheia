/// Copies sensitive text to the device-local clipboard for a limited time.
abstract interface class SecureClipboard {
  /// [expiresIn] must be at least one millisecond.
  Future<void> copy(String text, {required Duration expiresIn});
}
