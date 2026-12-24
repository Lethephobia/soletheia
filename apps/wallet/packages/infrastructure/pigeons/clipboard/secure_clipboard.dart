import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon_bridge/clipboard/secure_clipboard_api.dart',
    swiftOut: 'darwin/infrastructure/Sources/infrastructure/Clipboard/SecureClipboardApi.g.swift',
  ),
)
@HostApi()
abstract class SecureClipboardApi {
  void copy(String text, int expiresInMilliseconds);
}
