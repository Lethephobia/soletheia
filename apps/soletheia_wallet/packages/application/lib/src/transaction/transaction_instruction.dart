import 'package:freezed_annotation/freezed_annotation.dart';

import 'instruction_data.dart';
import 'instruction_stack_height.dart';
import 'transaction_account_index.dart';

part 'transaction_instruction.freezed.dart';

/// Account indices preserve the order and repeated arguments of the call.
@Freezed(copyWith: false)
sealed class TransactionInstruction with _$TransactionInstruction {
  const factory TransactionInstruction({
    required TransactionAccountIndex programIdIndex,
    required List<TransactionAccountIndex> accounts,
    required InstructionData data,
    InstructionStackHeight? stackHeight,
  }) = _TransactionInstruction;
}
