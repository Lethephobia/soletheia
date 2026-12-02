import 'package:freezed_annotation/freezed_annotation.dart';

import 'custom_program_error_code.dart';
import 'instruction_index.dart';

part 'transaction_execution_error.freezed.dart';

/// An on-chain execution failure reported in a history entry's `err` field.
@freezed
sealed class TransactionExecutionError with _$TransactionExecutionError {
  const factory TransactionExecutionError.instruction({
    required InstructionIndex instructionIndex,
    required String kind,
    CustomProgramErrorCode? customCode,
    String? detailsJson,
  }) = InstructionExecutionError;

  /// [detailsJson] preserves the payload of a data-carrying transaction error.
  const factory TransactionExecutionError.transaction(
    String kind, {
    String? detailsJson,
  }) = NamedTransactionExecutionError;
}
