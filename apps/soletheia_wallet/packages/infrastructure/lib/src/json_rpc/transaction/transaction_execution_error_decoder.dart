import 'package:application/transaction.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show stringifyJsonWithBigInts;

import '../json_rpc_exception.dart';

abstract final class TransactionExecutionErrorDecoder {
  static TransactionExecutionError? decode(Object? raw) {
    if (raw == null) return null;
    if (raw is String) return TransactionExecutionError.transaction(raw);
    if (raw is! Map<String, Object?> || raw.length != 1) {
      throw const JsonRpcInvalidResponse();
    }
    final variant = raw.entries.single;
    if (variant.key == 'InstructionError') {
      if (variant.value case [final int index, final error]) {
        final instructionIndex = InstructionIndex(index);
        if (error is String) {
          return TransactionExecutionError.instruction(
            instructionIndex: instructionIndex,
            kind: error,
          );
        }
        if (error is Map<String, Object?> && error.length == 1) {
          final detail = error.entries.single;
          if (detail.key == 'Custom') {
            final code = detail.value;
            if (code is! int) throw const JsonRpcInvalidResponse();
            return TransactionExecutionError.instruction(
              instructionIndex: instructionIndex,
              kind: detail.key,
              customCode: CustomProgramErrorCode(code),
            );
          }
          return TransactionExecutionError.instruction(
            instructionIndex: instructionIndex,
            kind: detail.key,
            detailsJson: stringifyJsonWithBigInts(detail.value),
          );
        }
      }
      throw const JsonRpcInvalidResponse();
    }
    return TransactionExecutionError.transaction(
      variant.key,
      detailsJson: stringifyJsonWithBigInts(variant.value),
    );
  }
}
