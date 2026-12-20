import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_review_view_state.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionReviewViewState with _$TransactionReviewViewState {
  const TransactionReviewViewState._();

  const factory TransactionReviewViewState({
    required Cluster cluster,
    required TransactionReview review,
    @Default({})
    Map<(MintAccountAddress, TokenAccountAddress), AccountAddress>
    draftTokenOwners,
  }) = _TransactionReviewViewState;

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
