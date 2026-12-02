sealed class SlotException implements Exception {
  const SlotException();
}

final class SlotOutOfRange extends SlotException {
  const SlotOutOfRange(this.value);

  final int value;
}
