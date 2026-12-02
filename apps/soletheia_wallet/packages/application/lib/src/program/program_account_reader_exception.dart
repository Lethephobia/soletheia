sealed class ProgramAccountReaderException implements Exception {
  const ProgramAccountReaderException();
}

final class ProgramAccountReadFailed extends ProgramAccountReaderException {
  const ProgramAccountReadFailed(this.cause);

  final Exception cause;
}
