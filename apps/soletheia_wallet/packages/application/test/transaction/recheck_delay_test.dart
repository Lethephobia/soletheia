import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects zero and negative delays', () {
    for (final value in [Duration.zero, const Duration(microseconds: -1)]) {
      expect(() => RecheckDelay(value), throwsA(isA<InvalidRecheckDelay>()));
    }
  });

  test('doubles the delay and stops at the maximum', () {
    final max = RecheckDelay(const Duration(seconds: 30));
    var delay = RecheckDelay(const Duration(seconds: 1));
    for (final seconds in [2, 4, 8, 16, 30, 30]) {
      delay = delay.next(max: max);
      expect(delay, RecheckDelay(Duration(seconds: seconds)));
    }
  });

  test('caps the result before doubling would overflow', () {
    final delay = RecheckDelay(const Duration(microseconds: 1 << 62));
    final max = RecheckDelay(const Duration(microseconds: 0x7fffffffffffffff));
    expect(delay.next(max: max), max);
  });
}
