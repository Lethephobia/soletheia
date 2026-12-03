import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts transfer fees from zero through 100 percent', () {
    expect(TransferFeeBasisPoints(0).value, 0);
    expect(TransferFeeBasisPoints(10000).value, 10000);
    for (final value in [-1, 10001]) {
      expect(
        () => TransferFeeBasisPoints(value),
        throwsA(isA<TransferFeeBasisPointsOutOfRange>()),
      );
    }
  });

  test('formats the percentage exactly without trailing zeros', () {
    expect(TransferFeeBasisPoints(0).toPercentageString(), '0');
    expect(TransferFeeBasisPoints(1).toPercentageString(), '0.01');
    expect(TransferFeeBasisPoints(25).toPercentageString(), '0.25');
    expect(TransferFeeBasisPoints(100).toPercentageString(), '1');
    expect(TransferFeeBasisPoints(250).toPercentageString(), '2.5');
    expect(TransferFeeBasisPoints(10000).toPercentageString(), '100');
  });
}
