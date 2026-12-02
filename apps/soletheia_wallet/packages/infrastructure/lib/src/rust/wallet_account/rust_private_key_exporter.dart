import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/export_private_key.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/keypair/private_key_exporter_error.dart'
    as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustPrivateKeyExporter implements PrivateKeyExporter {
  const RustPrivateKeyExporter();

  @override
  Future<PrivateKey> export(AccountAddress address) async {
    try {
      final base58 = await rust.exportPrivateKey(
        address: rust.AccountAddress(value: rust.U8Array32(address.bytes)),
      );
      return PrivateKey(base58);
    } on rust.PrivateKeyExporterError catch (error) {
      throw switch (error) {
        rust.PrivateKeyExporterError_Canceled() =>
          const PrivateKeyExporterCanceledException(),
        rust.PrivateKeyExporterError_NotFound() =>
          const PrivateKeyExporterNotFoundException(),
        rust.PrivateKeyExporterError_InvalidRecord() =>
          const PrivateKeyExporterInvalidRecordException(),
        rust.PrivateKeyExporterError_Keychain(:final field0) =>
          PrivateKeyExporterStorageException(field0),
        rust.PrivateKeyExporterError_UnsupportedPlatform() =>
          const PrivateKeyExporterUnsupportedException(),
      };
    }
  }
}
