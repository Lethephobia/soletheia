import 'package:application/application.dart';

import '../../rust_bridge/api/wallet_account/export_mnemonic.dart' as rust;
import '../../rust_bridge/application/mnemonic/mnemonic_exporter_error.dart'
    as rust;
import '../../rust_bridge/application/storage/mnemonic_id.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustMnemonicExporter implements MnemonicExporter {
  const RustMnemonicExporter();

  @override
  Future<Mnemonic> export(MnemonicId id) async {
    try {
      final words = await rust.exportMnemonic(
        id: rust.MnemonicId(value: rust.U8Array16(id.bytes)),
      );
      return Mnemonic(words);
    } on rust.MnemonicExporterError catch (error) {
      throw switch (error) {
        rust.MnemonicExporterError_Canceled() =>
          const MnemonicExporterCanceledException(),
        rust.MnemonicExporterError_NotFound() =>
          const MnemonicExporterNotFoundException(),
        rust.MnemonicExporterError_InvalidRecord() =>
          const MnemonicExporterInvalidRecordException(),
        rust.MnemonicExporterError_Keychain(:final field0) =>
          MnemonicExporterStorageException(field0),
        rust.MnemonicExporterError_UnsupportedPlatform() =>
          const MnemonicExporterUnsupportedException(),
      };
    }
  }
}
