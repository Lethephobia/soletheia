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
