import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses SOL exactly down to one lamport and up to u64 max', () {
    expect(Sol.tryParse('0')?.lamports.value, BigInt.zero);
    expect(Sol.tryParse('.000000001')?.lamports.value, BigInt.one);
    expect(Sol.tryParse('001.20')?.lamports.value, BigInt.from(1200000000));
    final max = Sol.tryParse('18446744073.709551615');
    expect(max?.lamports.value, (BigInt.one << 64) - BigInt.one);
    expect(max?.toDecimalString(), '18446744073.709551615');
  });

  test('rejects invalid, overprecise and overflowing SOL amounts', () {
    for (final input in [
      '',
      '.',
      '-1',
      '1.2.3',
      '1e3',
      '0x10',
      '1,2',
      '0.0000000001',
      '18446744073.709551616',
    ]) {
      expect(Sol.tryParse(input), isNull, reason: input);
    }
  });
}
