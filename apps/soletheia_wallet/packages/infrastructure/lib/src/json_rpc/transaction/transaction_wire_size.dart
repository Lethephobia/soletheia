import 'package:application/account.dart';
import 'package:application/transaction.dart';

/// Wire size of the signed transaction, excluding execution metadata and CPIs.
abstract final class TransactionWireSize {
  static TransactionByteSize calculate({
    required TransactionVersion version,
    required int signatureCount,
    required int staticKeyCount,
    required List<TransactionInstruction> instructions,
    required TransactionConfig? config,
    required List<Object?>? addressTableLookups,
  }) {
    // All formats contain the three-byte message header and recent blockhash.
    var size =
        signatureCount * TransactionSignature.byteLength +
        3 +
        staticKeyCount * AccountAddress.byteLength +
        Blockhash.byteLength;
    if (version == TransactionVersion.v1) {
      // Version, config mask, instruction count and address count. The
      // signature count is already in the header. Explicit zeros occupy space.
      size += 1 + 4 + 1 + 1;
      if (config?.priorityFee != null) size += 8;
      if (config?.computeUnitLimit != null) size += 4;
      if (config?.loadedAccountsDataSizeLimit != null) size += 4;
      if (config?.heapSize != null) size += 4;
      for (final instruction in instructions) {
        size += 4 + instruction.accounts.length + instruction.data.bytes.length;
      }
      return TransactionByteSize(size);
    }

    size +=
        _prefix(signatureCount) +
        _prefix(staticKeyCount) +
        _prefix(instructions.length);
    for (final instruction in instructions) {
      final keys = instruction.accounts.length;
      final data = instruction.data.bytes.length;
      size += 1 + _prefix(keys) + keys + _prefix(data) + data;
    }
    if (version == TransactionVersion.v0) {
      // Only table addresses and index vectors are serialized, not loaded keys.
      final lookups = addressTableLookups ?? const [];
      size += 1 + _prefix(lookups.length);
      for (final lookup in lookups.cast<Map<String, Object?>>()) {
        final writable = (lookup['writableIndexes'] as List<Object?>).length;
        final readonly = (lookup['readonlyIndexes'] as List<Object?>).length;
        size +=
            AccountAddress.byteLength +
            _prefix(writable) +
            writable +
            _prefix(readonly) +
            readonly;
      }
    }
    return TransactionByteSize(size);
  }

  // Byte width of a compact-u16 vector length.
  static int _prefix(int length) => switch (length) {
    < 128 => 1,
    < 16384 => 2,
    _ => 3,
  };
}
