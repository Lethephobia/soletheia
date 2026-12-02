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
