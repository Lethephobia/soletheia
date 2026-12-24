import 'mnemonic.dart';
import 'mnemonic_id.dart';

/// Exports the stored mnemonic words in their original order.
abstract interface class MnemonicExporter {
  Future<Mnemonic> export(MnemonicId id);
}
