import 'package:freezed_annotation/freezed_annotation.dart';

import 'signable_transaction.dart';
import 'signed_transaction.dart';

part 'transaction_signing_result.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionSigningResult with _$TransactionSigningResult {
  /// Additional signatures are required before submission.
  const factory TransactionSigningResult.signable(
    SignableTransaction transaction,
  ) = SignableTransactionResult;

  /// All required signatures are present.
  const factory TransactionSigningResult.signed(
    SignedTransaction transaction,
  ) = SignedTransactionResult;
}
