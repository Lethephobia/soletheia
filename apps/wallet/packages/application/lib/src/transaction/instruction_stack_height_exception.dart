sealed class InstructionStackHeightException implements Exception {
  const InstructionStackHeightException();
}

final class InstructionStackHeightOutOfRange
    extends InstructionStackHeightException {
  const InstructionStackHeightOutOfRange(this.value);

  final int value;
}
