import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'transaction_execution_error.dart';
import 'transaction_inner_instructions.dart';

part 'transaction_meta.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionMeta with _$TransactionMeta {
  const factory TransactionMeta({
    required Lamports fee,
    required TransactionExecutionError? err,

    /// Null when CPI recording was unavailable, empty when no CPI occurred.
    required List<TransactionInnerInstructions>? innerInstructions,
  }) = _TransactionMeta;
}
