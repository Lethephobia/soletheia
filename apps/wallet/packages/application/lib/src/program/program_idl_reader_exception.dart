sealed class ProgramIdlReaderException implements Exception {
  const ProgramIdlReaderException();
}

final class ProgramIdlReadFailed extends ProgramIdlReaderException {
  const ProgramIdlReadFailed(this.cause);

  final Exception cause;
}
