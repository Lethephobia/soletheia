import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts only unsigned 64-bit member numbers', () {
    final limit = BigInt.one << 64;
    expect(TokenGroupMemberNumber(BigInt.zero).value, BigInt.zero);
    expect(
      TokenGroupMemberNumber(limit - BigInt.one).value,
      limit - BigInt.one,
    );
    for (final value in [-BigInt.one, limit]) {
      expect(
        () => TokenGroupMemberNumber(value),
        throwsA(isA<TokenGroupMemberNumberOutOfRange>()),
      );
    }
  });
}
