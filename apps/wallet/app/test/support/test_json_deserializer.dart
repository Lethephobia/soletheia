import 'dart:convert';
import 'dart:typed_data';

import 'package:application/json.dart';

final class TestJsonDeserializer implements JsonDeserializer {
  const TestJsonDeserializer();

  @override
  Future<Object?> deserialize(Uint8List source) async {
    return jsonDecode(utf8.decode(source));
  }
}
