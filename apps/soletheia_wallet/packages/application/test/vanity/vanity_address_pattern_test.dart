import 'package:application/vanity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts either end alone or both ends, preserving case', () {
    expect(VanityAddressPattern(prefix: 'Ab').suffix, isEmpty);
    expect(VanityAddressPattern(suffix: 'ab').prefix, isEmpty);
    final pattern = VanityAddressPattern(prefix: 'Ab', suffix: 'ab');
    expect(pattern, VanityAddressPattern(prefix: 'Ab', suffix: 'ab'));
    expect(pattern, isNot(VanityAddressPattern(prefix: 'ab', suffix: 'ab')));
  });

  test('requires a nonempty pattern of Base58 digits', () {
    expect(
      () => VanityAddressPattern(),
      throwsA(isA<EmptyVanityAddressPattern>()),
    );
    for (final text in ['0', 'O', 'I', 'l', ' ab', 'ab\n', 'あ']) {
      expect(
        () => VanityAddressPattern(prefix: text),
        throwsA(isA<InvalidVanityAddressCharacters>()),
      );
      expect(
        () => VanityAddressPattern(suffix: text),
        throwsA(isA<InvalidVanityAddressCharacters>()),
      );
    }
  });

  test('limits each part to 44 digits while allowing overlap', () {
    final full = '2' * 44;
    expect(VanityAddressPattern(prefix: full, suffix: full).prefix, full);
    expect(
      () => VanityAddressPattern(prefix: '${full}2'),
      throwsA(isA<VanityAddressPartTooLong>()),
    );
    expect(
      () => VanityAddressPattern(suffix: '${full}2'),
      throwsA(isA<VanityAddressPartTooLong>()),
    );
  });
}
