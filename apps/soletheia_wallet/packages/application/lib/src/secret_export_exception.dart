/// Failure to export a secret from device storage.
sealed class SecretExportException implements Exception {
  const SecretExportException();
}

final class SecretExportCanceledException extends SecretExportException {
  const SecretExportCanceledException();
}

final class SecretExportNotFoundException extends SecretExportException {
  const SecretExportNotFoundException();
}

final class SecretExportInvalidRecordException extends SecretExportException {
  const SecretExportInvalidRecordException();
}

final class SecretExportStorageException extends SecretExportException {
  const SecretExportStorageException(this.status);

  final int status;
}

final class SecretExportUnsupportedException extends SecretExportException {
  const SecretExportUnsupportedException();
}
