import 'package:application/account.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';

/// Resolves the indices used by compiled instructions, including CPIs.
abstract final class TransactionAccountDecoder {
  static const _maxAccounts = TransactionAccountIndex.maxValue + 1;
  static final _invalidBase58 = RegExp('[^1-9A-HJ-NP-Za-km-z]');

  static List<TransactionAccount> decode({
    required Map<String, Object?> message,
    required int signatureCount,
    required TransactionVersion version,
    required Object? loadedAddresses,
  }) {
    if (message case {
      'accountKeys': final List<Object?> keys,
      'header': {
        'numRequiredSignatures': final int requiredSignatures,
        'numReadonlySignedAccounts': final int readonlySigned,
        'numReadonlyUnsignedAccounts': final int readonlyUnsigned,
      },
    }) {
      // The first account pays the fee and must be a writable signer.
      if (requiredSignatures != signatureCount ||
          requiredSignatures > keys.length ||
          keys.length > _maxAccounts ||
          readonlySigned < 0 ||
          readonlySigned >= requiredSignatures ||
          readonlyUnsigned < 0 ||
          readonlyUnsigned > keys.length - requiredSignatures) {
        throw const JsonRpcInvalidResponse();
      }

      final (writable, readonly) = switch (loadedAddresses) {
        null => (const <Object?>[], const <Object?>[]),
        {
          'writable': final List<Object?> writable,
          'readonly': final List<Object?> readonly,
        } =>
          (writable, readonly),
        _ => throw const JsonRpcInvalidResponse(),
      };
      if (keys.length + writable.length + readonly.length > _maxAccounts) {
        throw const JsonRpcInvalidResponse();
      }
      _checkLookups(
        version,
        message['addressTableLookups'],
        writable.length,
        readonly.length,
      );

      // All writable lookups precede all readonly lookups across all tables.
      return [
        for (final (index, key) in keys.indexed)
          TransactionAccount(
            pubkey: _address(key),
            signer: index < requiredSignatures,
            writable: index < requiredSignatures
                ? index < requiredSignatures - readonlySigned
                : index < keys.length - readonlyUnsigned,
            source: TransactionAccountSource.transaction,
          ),
        for (final key in writable) _loaded(key, writable: true),
        for (final key in readonly) _loaded(key, writable: false),
      ];
    }
    throw const JsonRpcInvalidResponse();
  }

  static TransactionAccount _loaded(Object? key, {required bool writable}) {
    return TransactionAccount(
      pubkey: _address(key),
      signer: false,
      writable: writable,
      source: TransactionAccountSource.lookupTable,
    );
  }

  static AccountAddress _address(Object? key) {
    if (key is! String ||
        key.length < 32 ||
        key.length > 44 ||
        _invalidBase58.hasMatch(key)) {
      throw const JsonRpcInvalidResponse();
    }
    return AccountAddress.fromBase58(key);
  }

  static void _checkLookups(
    TransactionVersion version,
    Object? lookups,
    int writableCount,
    int readonlyCount,
  ) {
    if (lookups == null || (lookups is List<Object?> && lookups.isEmpty)) {
      if (writableCount != 0 || readonlyCount != 0) {
        throw const JsonRpcInvalidResponse();
      }
      return;
    }
    if (version != TransactionVersion.v0 || lookups is! List<Object?>) {
      throw const JsonRpcInvalidResponse();
    }
    for (final lookup in lookups) {
      if (lookup case {
        'writableIndexes': final List<Object?> writable,
        'readonlyIndexes': final List<Object?> readonly,
      }) {
        for (final index in writable.followedBy(readonly)) {
          if (index is! int ||
              index < 0 ||
              index > TransactionAccountIndex.maxValue) {
            throw const JsonRpcInvalidResponse();
          }
        }
        writableCount -= writable.length;
        readonlyCount -= readonly.length;
      } else {
        throw const JsonRpcInvalidResponse();
      }
    }
    if (writableCount != 0 || readonlyCount != 0) {
      throw const JsonRpcInvalidResponse();
    }
  }
}
