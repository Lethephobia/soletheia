import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts only positive normal binary64 multipliers', () {
    const smallestNormal = 2.2250738585072014e-308;
    for (final value in [smallestNormal, 1.25, double.maxFinite]) {
      expect(ScaledUiAmountMultiplier(value).value, value);
    }
    for (final value in [
      -1.0,
      -0.0,
      0.0,
      double.minPositive,
      smallestNormal / 2,
      double.infinity,
      double.nan,
    ]) {
      expect(
        () => ScaledUiAmountMultiplier(value),
        throwsA(isA<ScaledUiAmountMultiplierOutOfRange>()),
      );
    }
  });
}
