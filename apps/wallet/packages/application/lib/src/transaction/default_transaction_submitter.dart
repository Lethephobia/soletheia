import 'package:flutter/foundation.dart' show listEquals, mapEquals, setEquals;

import '../account/account_address.dart';
import '../token/mint_account_address.dart';
import 'transaction_account_index.dart';
import 'transaction_draft.dart';
import 'transaction_review.dart';
import 'transaction_reviewer.dart';
import 'transaction_reviewer_exception.dart';
import 'transaction_sender.dart';
import 'transaction_sender_exception.dart';
import 'transaction_signer.dart';
import 'transaction_signer_exception.dart';
import 'transaction_signing_result.dart';
import 'transaction_simulation.dart';
import 'transaction_submission_result.dart';
import 'transaction_submitter.dart';
import 'transaction_submitter_exception.dart';
import 'transaction_token_balance.dart';

final class DefaultTransactionSubmitter implements TransactionSubmitter {
  const DefaultTransactionSubmitter({
    required this.reviewer,
    required this.signer,
    required this.sender,
  });

  final TransactionReviewer reviewer;
  final TransactionSigner signer;
  final TransactionSender sender;

  @override
  Future<TransactionSubmissionResult> submit({
    required TransactionDraft draft,
    required TransactionReview review,
    required List<AccountAddress> signers,
  }) async {
    final authorized = List<AccountAddress>.unmodifiable(signers);
    final TransactionReview refreshed;
    try {
      refreshed = await reviewer.review(draft);
      if (refreshed.simulation.err != null) {
        throw TransactionReviewExecutionFailed(refreshed.simulation);
      }
      if (refreshed.simulation.fee == null) throw const MissingReviewFee();
    } on TransactionReviewerException catch (error) {
      throw TransactionSubmitReviewFailed(error);
    }

    // The blockhash, simulation slot and logs may change on every review.
    if (review.simulation.err != null ||
        review.draft != refreshed.draft ||
        review.config != refreshed.config ||
        !listEquals(review.built.accounts, refreshed.built.accounts) ||
        review.simulation.fee != refreshed.simulation.fee ||
        !_sameSolChanges(review.simulation, refreshed.simulation) ||
        !_sameTokenChanges(review.simulation, refreshed.simulation)) {
      return TransactionSubmissionResult.reviewRequired(refreshed);
    }

    // The composer builds an unsigned message. Do not request key access for
    // a different signer set, or for a transaction we cannot finish signing.
    final requiredSigners = {
      for (final account in refreshed.built.accounts)
        if (account.signer) account.pubkey,
    };
    if (authorized.isEmpty ||
        authorized.length != requiredSigners.length ||
        !setEquals(authorized.toSet(), requiredSigners)) {
      throw const TransactionSubmitSignerMismatch();
    }

    final TransactionSigningResult result;
    try {
      result = await signer.sign(
        transaction: refreshed.built.transaction,
        signers: authorized,
      );
    } on TransactionSignerException catch (error) {
      throw TransactionSubmitSigningFailed(error);
    }
    if (result is! SignedTransactionResult) {
      throw const IncompleteTransactionSignatures();
    }

    final latest = refreshed.latestBlockhash;
    try {
      final signature = await sender.send(
        result.transaction,
        minContextSlot: latest.contextSlot,
      );
      return TransactionSubmissionResult.submitted(
        signature: signature,
        lastValidBlockHeight: latest.lastValidBlockHeight,
      );
    } on TransactionSenderException catch (error) {
      throw TransactionSubmitSendFailed(error);
    }
  }

  bool _sameSolChanges(
    TransactionSimulation approved,
    TransactionSimulation fresh,
  ) {
    final before = approved.preBalances;
    final after = approved.postBalances;
    final nextBefore = fresh.preBalances;
    final nextAfter = fresh.postBalances;
    if (before == null ||
        after == null ||
        nextBefore == null ||
        nextAfter == null) {
      return listEquals(before, nextBefore) && listEquals(after, nextAfter);
    }
    if (before.length != after.length ||
        before.length != nextBefore.length ||
        before.length != nextAfter.length) {
      return false;
    }
    for (var i = 0; i < before.length; i++) {
      // Preserve zero crossings (funding and closing) as well as the net change.
      final delta = after[i].value - before[i].value;
      if (delta != nextAfter[i].value - nextBefore[i].value ||
          before[i].value.sign != nextBefore[i].value.sign ||
          after[i].value.sign != nextAfter[i].value.sign) {
        return false;
      }
    }
    return true;
  }

  bool _sameTokenChanges(
    TransactionSimulation approved,
    TransactionSimulation fresh,
  ) {
    final before = approved.preTokenBalances;
    final after = approved.postTokenBalances;
    final nextBefore = fresh.preTokenBalances;
    final nextAfter = fresh.postTokenBalances;
    if (before == null ||
        after == null ||
        nextBefore == null ||
        nextAfter == null) {
      return listEquals(before, nextBefore) && listEquals(after, nextAfter);
    }

    // An owner or mint can change even when the token amount stays the same.
    return _sameTokenAccounts(before, nextBefore) &&
        _sameTokenAccounts(after, nextAfter) &&
        mapEquals(_tokenChanges(approved), _tokenChanges(fresh));
  }

  bool _sameTokenAccounts(
    List<TransactionTokenBalance> approved,
    List<TransactionTokenBalance> fresh,
  ) {
    if (approved.length != fresh.length) return false;
    final byIndex = {for (final item in approved) item.accountIndex: item};
    for (final item in fresh) {
      final previous = byIndex.remove(item.accountIndex);
      if (previous == null ||
          previous.mint != item.mint ||
          previous.owner != item.owner ||
          previous.decimals != item.decimals) {
        return false;
      }
    }
    return true;
  }

  Map<(TransactionAccountIndex, MintAccountAddress), BigInt> _tokenChanges(
    TransactionSimulation simulation,
  ) {
    return {
      for (final entry in simulation.tokenBalanceChanges.entries)
        for (final change in entry.value)
          (entry.key, change.mint): change.amount,
    };
  }
}
