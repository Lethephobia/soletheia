import 'dart:typed_data';

abstract interface class JsonDeserializer {
  /// Deserializes UTF-8 JSON, preserving integers above the native int range as BigInt.
  Future<Object?> deserialize(Uint8List source);
}
