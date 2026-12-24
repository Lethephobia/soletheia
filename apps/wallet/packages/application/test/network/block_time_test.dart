import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes DateTime to UTC and reads signed Unix seconds', () {
    final utc = DateTime.utc(1969, 12, 31, 23, 59, 59);
    final time = BlockTime(utc.toLocal());
    expect(time.value.isUtc, isTrue);
    expect(time, BlockTime.fromUnixSeconds(-1));
    expect(BlockTime.fromUnixSeconds(0).value, DateTime.utc(1970));
  });

  test('rejects unrepresentable timestamps before multiplying by 1000', () {
    const max = 8640000000000;
    for (final seconds in [-max, max]) {
      expect(
        BlockTime.fromUnixSeconds(seconds).value.millisecondsSinceEpoch,
        seconds * 1000,
      );
    }
    for (final seconds in [-max - 1, max + 1, -9223372036854775807 - 1]) {
      expect(
        () => BlockTime.fromUnixSeconds(seconds),
        throwsA(isA<BlockTimeOutOfRange>()),
      );
    }
  });
}
