import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/slot.dart';
import 'transaction_confirmation_status.dart';
import 'transaction_execution_error.dart';

part 'transaction_confirmation.freezed.dart';

/// The observed commitment and execution outcome at the transaction's slot.
@Freezed(copyWith: false)
sealed class TransactionConfirmation with _$TransactionConfirmation {
  const factory TransactionConfirmation({
    required Slot slot,
    required TransactionConfirmationStatus? confirmationStatus,
    required TransactionExecutionError? err,
  }) = _TransactionConfirmation;
}
