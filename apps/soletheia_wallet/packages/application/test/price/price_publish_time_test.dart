import 'package:application/price.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'normalizes to UTC and compares instants with microsecond precision',
    () {
      final utc = DateTime.utc(2026, 11, 21, 12, 0, 0, 0, 1);
      final local = PricePublishTime(utc.toLocal());
      final same = PricePublishTime(utc);
      final next = PricePublishTime(utc.add(const Duration(microseconds: 1)));

      expect(local.value.isUtc, isTrue);
      expect(local.value, utc);
      expect(local, same);
      expect(local.isAfter(same), isFalse);
      expect(next.isAfter(local), isTrue);
      expect(local.isAfter(next), isFalse);
    },
  );

  test('accepts positive Unix seconds within the DateTime range', () {
    expect(PricePublishTime.tryFromUnixSeconds(-1), isNull);
    expect(PricePublishTime.tryFromUnixSeconds(0), isNull);
    expect(
      PricePublishTime.tryFromUnixSeconds(1)?.value,
      DateTime.utc(1970, 1, 1, 0, 0, 1),
    );
    expect(
      PricePublishTime.tryFromUnixSeconds(8640000000000)?.value,
      DateTime.utc(275760, 9, 13),
    );
    expect(PricePublishTime.tryFromUnixSeconds(8640000000001), isNull);
  });
}
