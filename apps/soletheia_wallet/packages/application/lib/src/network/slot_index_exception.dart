sealed class SlotIndexException implements Exception {
  const SlotIndexException();
}

final class SlotIndexOutOfRange extends SlotIndexException {
  const SlotIndexOutOfRange(this.value);

  final int value;
}
