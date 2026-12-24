import 'package:freezed_annotation/freezed_annotation.dart';

import 'built_transaction.dart';
import 'latest_blockhash.dart';
import 'transaction_config.dart';
import 'transaction_draft.dart';
import 'transaction_simulation.dart';

part 'transaction_review.freezed.dart';

/// The exact message that passed simulation, including its blockhash lifetime.
/// [draft] has fixed SOL amounts. [config] holds the resolved message limits.
@Freezed(copyWith: false)
sealed class TransactionReview with _$TransactionReview {
  const factory TransactionReview({
    required TransactionDraft draft,
    required TransactionConfig config,
    required LatestBlockhash latestBlockhash,
    required BuiltTransaction built,
    required TransactionSimulation simulation,
  }) = _TransactionReview;
}
