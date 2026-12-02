sealed class ProgramMetadataReaderException implements Exception {
  const ProgramMetadataReaderException();
}

final class ProgramMetadataReadFailed extends ProgramMetadataReaderException {
  const ProgramMetadataReadFailed(this.cause);

  final Exception cause;
}
