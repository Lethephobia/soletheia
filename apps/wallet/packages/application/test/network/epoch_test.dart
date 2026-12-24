import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts unsigned 64-bit epoch numbers', () {
    final limit = BigInt.one << 64;
    expect(Epoch(BigInt.zero).value, BigInt.zero);
    expect(Epoch(limit - BigInt.one).value, limit - BigInt.one);
    expect(() => Epoch(-BigInt.one), throwsA(isA<EpochOutOfRange>()));
    expect(() => Epoch(limit), throwsA(isA<EpochOutOfRange>()));
  });
}
