import 'dart:typed_data';

import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips Base58 and owns the 32 bytes', () {
    final bytes = Uint8List(32)..last = 1;
    final hash = Blockhash(bytes);
    bytes.last = 2;
    expect(hash.toBase58(), '${'1' * 31}2');
    expect(Blockhash.fromBase58(hash.toBase58()), hash);
    expect(() => hash.bytes.last = 0, throwsUnsupportedError);
  });

  test('reports invalid Base58 and decoded lengths separately', () {
    for (final value in ['0', 'O', ' ', 'あ', '1' * 45]) {
      expect(
        () => Blockhash.fromBase58(value),
        throwsA(isA<InvalidBlockhashEncoding>()),
      );
    }
    for (final length in [0, 31, 33]) {
      expect(
        () => Blockhash.fromBase58('1' * length),
        throwsA(
          isA<InvalidBlockhashLength>().having(
            (error) => error.actualBytes,
            'actualBytes',
            length,
          ),
        ),
      );
    }
  });
}
