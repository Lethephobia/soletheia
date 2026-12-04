sealed class SlotCountException implements Exception {
  const SlotCountException();
}

final class SlotCountOutOfRange extends SlotCountException {
  const SlotCountOutOfRange(this.value);

  final int value;
}
