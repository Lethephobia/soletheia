import 'dart:convert';
import 'dart:typed_data';

import 'package:application/json.dart';

/// Keeps mock transport calls within the fake clock's microtask queue.
final class TestJsonDeserializer implements JsonDeserializer {
  const TestJsonDeserializer();

  @override
  Future<Object?> deserialize(Uint8List source) async {
    try {
      return jsonDecode(utf8.decode(source));
    } on FormatException {
      throw const JsonDeserializerException();
    }
  }
}
