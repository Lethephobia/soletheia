import 'dart:typed_data';

import 'package:application/json.dart';

import '../../rust_bridge/api/json/deserialize_json.dart' as rust;
import '../../rust_bridge/application/json/json_value.dart' as rust;
import '../../rust_bridge/application/json/json_deserializer_error.dart'
    as rust;

final class RustJsonDeserializer implements JsonDeserializer {
  const RustJsonDeserializer();

  @override
  Future<Object?> deserialize(Uint8List source) async {
    try {
      return _value(await rust.deserializeJson(source: source));
    } on rust.JsonDeserializerError {
      throw const JsonDeserializerException();
    }
  }

  static Object? _value(rust.JsonValue raw) {
    return switch (raw) {
      rust.JsonValue_Null() => null,
      rust.JsonValue_Boolean(:final field0) => field0,
      rust.JsonValue_Integer(:final field0) => field0.toInt(),
      rust.JsonValue_Unsigned(:final field0) => field0,
      rust.JsonValue_Decimal(:final field0) => field0,
      rust.JsonValue_Text(:final field0) => field0,
      rust.JsonValue_Array(:final field0) => field0.map(_value).toList(),
      rust.JsonValue_Object(:final field0) => {
        for (final entry in field0.entries) entry.key: _value(entry.value),
      },
    };
  }
}
