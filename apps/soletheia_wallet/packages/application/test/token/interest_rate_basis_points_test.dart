import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats signed i16 rates as exact annual percentages', () {
    expect(InterestRateBasisPoints(-32768).toPercentageString(), '-327.68');
    expect(InterestRateBasisPoints(-1).toPercentageString(), '-0.01');
    expect(InterestRateBasisPoints(0).toPercentageString(), '0');
    expect(InterestRateBasisPoints(32767).toPercentageString(), '327.67');
    for (final value in [-32769, 32768]) {
      expect(
        () => InterestRateBasisPoints(value),
        throwsA(isA<InterestRateBasisPointsOutOfRange>()),
      );
    }
  });
}
