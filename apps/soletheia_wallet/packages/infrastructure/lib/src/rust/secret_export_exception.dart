import 'package:application/application.dart';

import '../rust_bridge/application/storage/secret_export_error.dart';

extension SecretExportErrorMapping on SecretExportError {
  SecretExportException toException() {
    return switch (this) {
      SecretExportError_Canceled() => const SecretExportCanceledException(),
      SecretExportError_NotFound() => const SecretExportNotFoundException(),
      SecretExportError_InvalidRecord() =>
        const SecretExportInvalidRecordException(),
      SecretExportError_Keychain(:final field0) => SecretExportStorageException(
        field0,
      ),
      SecretExportError_UnsupportedPlatform() =>
        const SecretExportUnsupportedException(),
    };
  }
}
