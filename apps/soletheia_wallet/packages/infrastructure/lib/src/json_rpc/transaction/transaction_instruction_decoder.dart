import 'package:application/transaction.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_exception.dart';

class TransactionInstructionDecoder {
  const TransactionInstructionDecoder(this.accountCount);

  // A CPI may carry up to 10 KiB of data, before Base58 expansion.
  static const _maxDataLength = 10 * 1024;
  static const _maxEncodedLength = 13985; // ceil(10240 * log(256) / log(58))
  static final _invalidBase58 = RegExp('[^1-9A-HJ-NP-Za-km-z]');

  final int accountCount;

  List<TransactionInstruction> decode(Object? instructions) {
    if (instructions is! List<Object?>) throw const JsonRpcInvalidResponse();
    return instructions.map(_instruction).toList(growable: false);
  }

  List<TransactionInnerInstructions>? decodeInner(Object? groups, int count) {
    if (groups == null) return null;
    if (groups is! List<Object?>) throw const JsonRpcInvalidResponse();
    final seen = <int>{};
    return [
      for (final group in groups)
        if (group case {'index': final int index, 'instructions': final calls}
            when index >= 0 && index < count && seen.add(index))
          TransactionInnerInstructions(
            index: InstructionIndex(index),
            instructions: decode(calls),
          )
        else
          throw const JsonRpcInvalidResponse(),
    ];
  }

  TransactionInstruction _instruction(Object? raw) {
    if (raw
        case {
          'programIdIndex': final int programIdIndex,
          'accounts': final List<Object?> accounts,
          'data': final String data,
        }
        when data.length <= _maxEncodedLength &&
            !_invalidBase58.hasMatch(data)) {
      final bytes = base58.decode(data);
      if (bytes.length > _maxDataLength) throw const JsonRpcInvalidResponse();
      return TransactionInstruction(
        programIdIndex: _index(programIdIndex),
        accounts: accounts.map(_index).toList(growable: false),
        data: InstructionData(bytes),
        stackHeight: switch (raw['stackHeight']) {
          null => null,
          final int height => InstructionStackHeight(height),
          _ => throw const JsonRpcInvalidResponse(),
        },
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  TransactionAccountIndex _index(Object? raw) {
    if (raw is! int || raw < 0 || raw >= accountCount) {
      throw const JsonRpcInvalidResponse();
    }
    return TransactionAccountIndex(raw);
  }
}
