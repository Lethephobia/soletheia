import 'dart:typed_data';

import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('owns immutable wire bytes and compares by content', () {
    final bytes = Uint8List.fromList([0x81, 1, 0, 1]);
    final transaction = SignableTransaction(bytes);
    final copy = SignableTransaction(bytes);
    bytes.first = 0;
    expect(transaction.bytes.first, 0x81);
    expect(transaction, copy);
    expect(() => transaction.bytes.first = 0, throwsUnsupportedError);
  });
}
