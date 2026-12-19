import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lamports accepts zero and rejects negative balances', () {
    expect(Lamports(BigInt.zero).value, BigInt.zero);
    expect(() => Lamports(-BigInt.one), throwsA(isA<NegativeLamports>()));
  });

  test('conversion to SOL preserves every lamport', () {
    final value = BigInt.parse('9007199254740993');
    expect(Lamports(value).toSol().lamports.value, value);
  });

  test('amount accepts zero and rejects negative base units', () {
    expect(TokenAmount(BigInt.zero).value, BigInt.zero);
    expect(() => TokenAmount(-BigInt.one), throwsA(isA<NegativeTokenAmount>()));
  });

  test('parses checked transfers as exact unsigned 64-bit units', () {
    final six = TokenDecimals(6);
    expect(TokenAmount.tryParse('.000001', six)?.value, BigInt.one);
    expect(TokenAmount.tryParse('001.23', six)?.value, BigInt.from(1230000));
    expect(TokenAmount.tryParse('1', TokenDecimals(0))?.value, BigInt.one);
    expect(TokenAmount.tryParse('0.1', TokenDecimals(0)), isNull);
    expect(
      TokenAmount.tryParse('18446744073709.551615', six)?.value,
      (BigInt.one << 64) - BigInt.one,
    );
    for (final input in [
      '18446744073709.551616',
      '1.0000001',
      '1e3',
      '-1',
      '.',
      '',
    ]) {
      expect(TokenAmount.tryParse(input, six), isNull, reason: input);
    }
  });

  test('decimals accepts the full unsigned byte range', () {
    for (final value in [0, 255]) {
      expect(TokenDecimals(value).value, value);
    }
    for (final value in [-1, 256]) {
      expect(
        () => TokenDecimals(value),
        throwsA(isA<TokenDecimalsOutOfRange>()),
      );
    }
  });
}
