import 'dart:typed_data';

import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all window requests use the same default and accept a typed limit', () {
    final cursor = TransactionSignature(Uint8List(64));
    final limit = TransactionHistoryWindowLimit(1);
    final requests = [
      const TransactionHistoryWindowRequest.latest(),
      TransactionHistoryWindowRequest.olderThan(cursor),
      TransactionHistoryWindowRequest.newerThan(cursor),
    ];
    for (final request in requests) {
      expect(request.limit, TransactionHistoryWindowLimit(30));
    }
    expect(TransactionHistoryWindowRequest.latest(limit: limit).limit, limit);
    expect(
      TransactionHistoryWindowRequest.olderThan(cursor, limit: limit).limit,
      limit,
    );
    expect(
      TransactionHistoryWindowRequest.newerThan(cursor, limit: limit).limit,
      limit,
    );
  });

  test('limits must be between one and one thousand inclusive', () {
    expect(TransactionHistoryWindowLimit(1).value, 1);
    expect(TransactionHistoryWindowLimit(1000).value, 1000);
    for (final size in [-1, 0, 1001]) {
      expect(
        () => TransactionHistoryWindowLimit(size),
        throwsA(isA<InvalidTransactionHistoryWindowLimit>()),
      );
    }
  });
}
