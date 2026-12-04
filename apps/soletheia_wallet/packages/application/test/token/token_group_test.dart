import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validates uint64 group sizes and permits a full or empty group', () {
    final limit = BigInt.one << 64;
    for (final value in [BigInt.zero, limit - BigInt.one]) {
      final size = TokenGroupSize(value);
      expect(TokenGroup(size: size, maxSize: size).size.value, value);
    }
    for (final value in [-BigInt.one, limit]) {
      expect(
        () => TokenGroupSize(value),
        throwsA(isA<TokenGroupSizeOutOfRange>()),
      );
    }
    final full = TokenGroup(
      size: TokenGroupSize(BigInt.one),
      maxSize: TokenGroupSize(BigInt.one),
    );
    expect(
      () => full.copyWith(maxSize: TokenGroupSize(BigInt.zero)),
      throwsA(isA<TokenGroupSizeExceedsMaximum>()),
    );
  });
}
