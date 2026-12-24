import 'dart:convert';
import 'dart:typed_data';

import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves an immutable 36-byte value and formats it as Base64', () {
    final bytes = Uint8List(36)..last = 255;
    final value = AeCiphertext(bytes);
    final expected = AeCiphertext(Uint8List.fromList(bytes));
    final encoded = base64Encode(bytes);
    bytes.last = 0;
    expect(value, expected);
    expect(value.toBase64(), encoded);
    expect(() => value.bytes[0] = 1, throwsUnsupportedError);
  });

  test('rejects an incorrect serialized length', () {
    for (final length in [35, 37]) {
      expect(
        () => AeCiphertext(Uint8List(length)),
        throwsA(isA<InvalidAeCiphertextLength>()),
      );
    }
  });
}
