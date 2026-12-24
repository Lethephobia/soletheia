import 'dart:convert';
import 'dart:typed_data';

import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves an immutable 64-byte value and formats it as Base64', () {
    final bytes = Uint8List(64)..last = 255;
    final value = ElGamalCiphertext(bytes);
    final expected = ElGamalCiphertext(Uint8List.fromList(bytes));
    final encoded = base64Encode(bytes);
    bytes.last = 0;
    expect(value, expected);
    expect(value.toBase64(), encoded);
    expect(() => value.bytes[0] = 1, throwsUnsupportedError);
  });

  test('rejects an incorrect serialized length', () {
    for (final length in [63, 65]) {
      expect(
        () => ElGamalCiphertext(Uint8List(length)),
        throwsA(isA<InvalidElGamalCiphertextLength>()),
      );
    }
  });
}
