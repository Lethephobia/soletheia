/// Failure to export a mnemonic from device storage.
sealed class MnemonicExporterException implements Exception {
  const MnemonicExporterException();
}

final class MnemonicExporterCanceledException
    extends MnemonicExporterException {
  const MnemonicExporterCanceledException();
}

final class MnemonicExporterNotFoundException
    extends MnemonicExporterException {
  const MnemonicExporterNotFoundException();
}

final class MnemonicExporterInvalidRecordException
    extends MnemonicExporterException {
  const MnemonicExporterInvalidRecordException();
}

final class MnemonicExporterStorageException extends MnemonicExporterException {
  const MnemonicExporterStorageException(this.status);

  final int status;
}

final class MnemonicExporterUnsupportedException
    extends MnemonicExporterException {
  const MnemonicExporterUnsupportedException();
}
