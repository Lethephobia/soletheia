/// Failure to export a private key from device storage.
sealed class PrivateKeyExporterException implements Exception {
  const PrivateKeyExporterException();
}

final class PrivateKeyExporterCanceledException
    extends PrivateKeyExporterException {
  const PrivateKeyExporterCanceledException();
}

final class PrivateKeyExporterNotFoundException
    extends PrivateKeyExporterException {
  const PrivateKeyExporterNotFoundException();
}

final class PrivateKeyExporterInvalidRecordException
    extends PrivateKeyExporterException {
  const PrivateKeyExporterInvalidRecordException();
}

final class PrivateKeyExporterStorageException
    extends PrivateKeyExporterException {
  const PrivateKeyExporterStorageException(this.status);

  final int status;
}

final class PrivateKeyExporterUnsupportedException
    extends PrivateKeyExporterException {
  const PrivateKeyExporterUnsupportedException();
}
