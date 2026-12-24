import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares slots by value and rejects negative slot numbers', () {
    expect(Slot(0).isBefore(Slot(1)), isTrue);
    expect(Slot(1).isBefore(Slot(1)), isFalse);
    expect({Slot(1): true}[Slot(1)], isTrue);
    expect(() => Slot(-1), throwsA(isA<SlotOutOfRange>()));
  });
}
