import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../wallet_account/wallet_account_network_query.dart';

part 'transaction_review_view_state.freezed.dart';

@freezed
sealed class TransactionReviewViewState with _$TransactionReviewViewState {
  const TransactionReviewViewState._();

  const factory TransactionReviewViewState({
    required WalletAccountNetworkQuery query,
    required TransactionDraft draft,
    @Default(AsyncData<TransactionSubmissionResult?>(null))
    AsyncValue<TransactionSubmissionResult?> submission,
    required TransactionReview review,
    @Default({})
    Map<(MintAccountAddress, TokenAccountAddress), AccountAddress>
    draftTokenOwners,
  }) = _TransactionReviewViewState;

  bool get submissionLocked {
    return switch (submission) {
      AsyncLoading() ||
      AsyncData(value: SubmittedTransaction()) ||
      AsyncError(
        error: TransactionSubmitSendFailed(
          cause: TransactionSendOutcomeUnknown(),
        ),
      ) => true,
      AsyncError(:final error) => error is! TransactionSubmitterException,
      _ => false,
    };
  }

  Map<(MintAccountAddress, TokenAccountAddress), AccountAddress>
  get tokenOwners {
    final keys = review.built.accountKeys;
    return {
      ...draftTokenOwners,
      for (final balance in [
        ...?review.simulation.preTokenBalances,
        ...?review.simulation.postTokenBalances,
      ])
        if (balance.owner case final owner?
            when balance.accountIndex.value < keys.length)
          (balance.mint, TokenAccountAddress(keys[balance.accountIndex.value])):
              owner,
    };
  }
}
