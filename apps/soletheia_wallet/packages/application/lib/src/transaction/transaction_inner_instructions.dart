import 'package:freezed_annotation/freezed_annotation.dart';

import 'instruction_index.dart';
import 'transaction_instruction.dart';

part 'transaction_inner_instructions.freezed.dart';

/// CPIs in execution order, grouped by their top-level instruction index.
@Freezed(copyWith: false)
sealed class TransactionInnerInstructions with _$TransactionInnerInstructions {
  const factory TransactionInnerInstructions({
    required InstructionIndex index,
    required List<TransactionInstruction> instructions,
  }) = _TransactionInnerInstructions;
}
