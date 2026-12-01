import 'dart:typed_data';

import 'package:application/inscription.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps immutable bytes and compares inscriptions by content', () {
    final input = Uint8List.fromList([0, 255]);
    final data = InscriptionData(input);
    final same = InscriptionData(Uint8List.fromList(input));
    input[0] = 1;

    expect(data.bytes, [0, 255]);
    expect(() => data.bytes[0] = 1, throwsUnsupportedError);
    expect({data}.contains(same), isTrue);
    expect(data, isNot(InscriptionData(input)));
  });
}
