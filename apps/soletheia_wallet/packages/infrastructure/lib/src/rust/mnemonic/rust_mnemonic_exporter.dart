import 'package:application/application.dart';

import '../../rust_bridge/api/account/export_mnemonic.dart' as rust;
import '../../rust_bridge/application/storage/mnemonic_id.dart' as rust;
import '../../rust_bridge/application/storage/secret_export_error.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;
import '../secret_export_exception.dart';

final class RustMnemonicExporter implements MnemonicExporter {
  const RustMnemonicExporter();

  @override
  Future<Mnemonic> export(MnemonicId id) async {
    try {
      final words = await rust.exportMnemonic(
        id: rust.MnemonicId(value: rust.U8Array16(id.bytes)),
      );
      return Mnemonic(words);
    } on rust.SecretExportError catch (error) {
      throw error.toException();
    }
  }
}
