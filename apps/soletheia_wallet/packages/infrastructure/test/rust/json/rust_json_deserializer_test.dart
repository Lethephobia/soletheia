import 'dart:convert';
import 'dart:typed_data';

import 'package:application/json.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const JsonDeserializer deserializer = RustJsonDeserializer();

  test('preserves nested JSON and the full Solana u64 range', () async {
    final value = await deserializer.deserialize(
      utf8.encode(
        '{"values":[null, true, "🌱", 1.25, -1, 9007199254740993, 9223372036854775807, 9223372036854775808, 18446744073709551615]}',
      ),
    );
    expect(value, {
      'values': [
        null,
        true,
        '🌱',
        1.25,
        -1,
        9007199254740993,
        9223372036854775807,
        BigInt.one << 63,
        (BigInt.one << 64) - BigInt.one,
      ],
    });
  });

  test('maps invalid JSON and UTF-8 to a deserializer exception', () async {
    for (final source in [
      utf8.encode('[] false'),
      Uint8List.fromList([34, 255, 34]),
    ]) {
      await expectLater(
        deserializer.deserialize(source),
        throwsA(isA<JsonDeserializerException>()),
      );
    }
  });
}
