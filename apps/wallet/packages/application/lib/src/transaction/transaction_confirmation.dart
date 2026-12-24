import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/slot.dart';
import 'transaction_confirmation_status.dart';
import 'transaction_execution_error.dart';

part 'transaction_confirmation.freezed.dart';

/// The observed commitment and execution outcome of a transaction.
@Freezed(copyWith: false)
sealed class TransactionConfirmation with _$TransactionConfirmation {
  const factory TransactionConfirmation({
    /// The execution slot, if known. Signature notifications only carry a context slot.
    required Slot? slot,
    required TransactionConfirmationStatus? confirmationStatus,
    required TransactionExecutionError? err,
  }) = _TransactionConfirmation;
}
