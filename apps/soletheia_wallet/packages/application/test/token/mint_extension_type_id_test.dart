import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves unknown uint16 IDs and identifies every known extension', () {
    for (final type in MintExtensionType.values) {
      expect(
        MintExtensionType.fromId(MintExtensionTypeId(type.id.value)),
        type,
      );
    }
    for (final value in [0, 65535]) {
      final id = MintExtensionTypeId(value);
      expect(id.value, value);
      expect(MintExtensionType.fromId(id), isNull);
    }
    for (final value in [-1, 65536]) {
      expect(
        () => MintExtensionTypeId(value),
        throwsA(isA<MintExtensionTypeIdOutOfRange>()),
      );
    }
  });
}
