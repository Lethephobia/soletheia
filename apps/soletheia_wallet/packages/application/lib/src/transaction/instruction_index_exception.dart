sealed class InstructionIndexException implements Exception {
  const InstructionIndexException();
}

final class InstructionIndexOutOfRange extends InstructionIndexException {
  const InstructionIndexOutOfRange(this.value);

  final int value;
}
