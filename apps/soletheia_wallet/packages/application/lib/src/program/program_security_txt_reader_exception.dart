sealed class ProgramSecurityTxtReaderException implements Exception {
  const ProgramSecurityTxtReaderException();
}

final class ProgramSecurityTxtReadFailed
    extends ProgramSecurityTxtReaderException {
  const ProgramSecurityTxtReadFailed(this.cause);
  final Exception cause;
}
