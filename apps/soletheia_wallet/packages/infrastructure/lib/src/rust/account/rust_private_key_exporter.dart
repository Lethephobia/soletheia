import 'package:application/application.dart';

import '../../rust_bridge/api/account/export_private_key.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/storage/secret_export_error.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;
import '../secret_export_exception.dart';

final class RustPrivateKeyExporter implements PrivateKeyExporter {
  const RustPrivateKeyExporter();

  @override
  Future<PrivateKey> export(AccountAddress address) async {
    try {
      final base58 = await rust.exportPrivateKey(
        address: rust.AccountAddress(value: rust.U8Array32(address.bytes)),
      );
      return PrivateKey(base58);
    } on rust.SecretExportError catch (error) {
      throw error.toException();
    }
  }
}
