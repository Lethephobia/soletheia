import 'dart:typed_data';

import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'validates transaction and instruction indexes using their own ranges',
    () {
      expect(TransactionIndex(0).value, 0);
      expect(TransactionIndex(0xffffffff).value, 0xffffffff);
      expect(InstructionIndex(0).value, 0);
      expect(InstructionIndex(255).value, 255);
      for (final value in [-1, 0x100000000]) {
        expect(
          () => TransactionIndex(value),
          throwsA(isA<TransactionIndexOutOfRange>()),
        );
      }
      for (final value in [-1, 256]) {
        expect(
          () => InstructionIndex(value),
          throwsA(isA<InstructionIndexOutOfRange>()),
        );
      }
    },
  );

  test(
    'indexes the full u8 account space and counts stack frames from one',
    () {
      expect(TransactionAccountIndex(0).value, 0);
      expect(TransactionAccountIndex(255).value, 255);
      for (final index in [-1, 256]) {
        expect(
          () => TransactionAccountIndex(index),
          throwsA(isA<TransactionAccountIndexOutOfRange>()),
        );
      }
      expect(InstructionStackHeight(1).value, 1);
      for (final height in [0, 0x100000000]) {
        expect(
          () => InstructionStackHeight(height),
          throwsA(isA<InstructionStackHeightOutOfRange>()),
        );
      }
    },
  );

  test(
    'instruction data owns immutable bytes and preserves leading zeroes',
    () {
      final bytes = Uint8List.fromList([0, 1]);
      final data = InstructionData(bytes);
      bytes[0] = 1;
      expect(data.toBase58(), '12');
      expect(data, InstructionData(Uint8List.fromList([0, 1])));
      expect(() => data.bytes[0] = 1, throwsUnsupportedError);
    },
  );

  test('custom program errors use the full unsigned 32-bit range', () {
    expect(CustomProgramErrorCode(0).value, 0);
    expect(
      CustomProgramErrorCode(0xffffffff),
      CustomProgramErrorCode(0xffffffff),
    );
    for (final value in [-1, 0x100000000]) {
      expect(
        () => CustomProgramErrorCode(value),
        throwsA(isA<CustomProgramErrorCodeOutOfRange>()),
      );
    }
  });
}
