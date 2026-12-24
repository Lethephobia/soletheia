import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon_bridge/keypair/keypair_file_api.dart',
    swiftOut: 'darwin/infrastructure/Sources/infrastructure/Keypair/KeypairFileApi.g.swift',
    swiftOptions: SwiftOptions(errorClassName: 'KeypairFileError'),
  ),
)
@HostApi()
abstract class KeypairFileApi {
  @async
  bool save(String filename, Uint8List json);
}
