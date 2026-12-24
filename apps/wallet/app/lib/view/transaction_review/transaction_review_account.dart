import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transaction/transaction_account_item.dart';

part 'transaction_review_account.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionReviewAccount with _$TransactionReviewAccount {
  const factory TransactionReviewAccount({
    required TransactionAccount account,
    required TransactionAccountItem item,
    required TransactionTokenBalance? createdToken,
    required bool createdSystem,
  }) = _TransactionReviewAccount;
}
