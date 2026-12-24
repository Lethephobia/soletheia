import 'dart:typed_data';

import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips a 64-byte signature and owns its immutable bytes', () {
    final bytes = Uint8List(64)..last = 1;
    final signature = TransactionSignature(bytes);
    final encoded = '${'1' * 63}2';
    final decoded = TransactionSignature.fromBase58(encoded);
    bytes.last = 2;
    expect(signature.toBase58(), encoded);
    expect({signature: true}[decoded], isTrue);
    expect(() => signature.bytes.last = 0, throwsUnsupportedError);
  });

  test('rejects invalid Base58, non-ASCII and wrong byte lengths', () {
    for (final text in ['0', 'O', ' ', 'é', 'あ', '1' * 89]) {
      expect(
        () => TransactionSignature.fromBase58(text),
        throwsA(isA<InvalidTransactionSignatureEncoding>()),
      );
    }
    for (final length in [0, 32, 63, 65]) {
      expect(
        () => TransactionSignature.fromBase58('1' * length),
        throwsA(isA<InvalidTransactionSignatureLength>()),
      );
    }
  });
}
