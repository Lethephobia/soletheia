import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

class _Reviewer implements TransactionReviewer {
  final drafts = <TransactionDraft>[];
  late TransactionReview result;
  TransactionReviewerException? failure;

  @override
  Future<TransactionReview> review(TransactionDraft draft) async {
    drafts.add(draft);
    if (failure case final error?) throw error;
    return result;
  }
}

class _Signer implements TransactionSigner {
  final transactions = <SignableTransaction>[];
  final signed = SignedTransaction(Uint8List.fromList([42]));
  List<AccountAddress>? addresses;
  TransactionSignerException? failure;
  bool partial = false;

  @override
  Future<TransactionSigningResult> sign({
    required SignableTransaction transaction,
    required List<AccountAddress> signers,
  }) async {
    transactions.add(transaction);
    addresses = signers;
    if (failure case final error?) throw error;
    if (partial) return TransactionSigningResult.signable(transaction);
    return TransactionSigningResult.signed(signed);
  }
}

class _Sender implements TransactionSender {
  final transactions = <SignedTransaction>[];
  final signature = TransactionSignature(Uint8List(64)..last = 1);
  Slot? slot;
  TransactionSenderException? failure;

  @override
  Future<TransactionSignature> send(
    SignedTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    transactions.add(transaction);
    slot = minContextSlot;
    if (failure case final error?) throw error;
    return signature;
  }
}

void main() {
  AccountAddress address(int i) => AccountAddress(Uint8List(32)..last = i);
  Lamports lamports(int value) => Lamports(BigInt.from(value));
  final payer = address(1);
  final destination = address(2);
  final mint = MintAccountAddress(address(3));
  final transfer = TransferSolInstructionDraft(
    source: payer,
    destination: destination,
    amount: const TransferSolAmount.max(),
  );
  final draft = TransactionDraft(feePayer: payer, instructions: [transfer]);

  TransactionTokenBalance token(
    int index,
    int amount, {
    AccountAddress? owner,
    MintAccountAddress? tokenMint,
  }) {
    return TransactionTokenBalance(
      accountIndex: TransactionAccountIndex(index),
      mint: tokenMint ?? mint,
      owner: owner ?? payer,
      amount: TokenAmount(BigInt.from(amount)),
      decimals: TokenDecimals(6),
    );
  }

  TransactionReview review({
    int slot = 20,
    int amount = 95,
    int? fee = 5,
    TransactionExecutionError? err,
    int limit = 1000,
    bool writable = true,
    bool secondSigner = false,
    List<int> before = const [100, 10],
    List<int> after = const [0, 105],
    List<TransactionTokenBalance>? preTokens,
    List<TransactionTokenBalance>? postTokens,
  }) {
    return TransactionReview(
      draft: draft.copyWith(
        instructions: [
          transfer.copyWith(amount: TransferSolAmount.fixed(lamports(amount))),
        ],
      ),
      config: TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.from(limit)),
      ),
      latestBlockhash: LatestBlockhash(
        blockhash: Blockhash(Uint8List(32)..last = slot),
        contextSlot: Slot(slot),
        lastValidBlockHeight: BlockHeight(BigInt.from(slot + 150)),
      ),
      built: BuiltTransaction(
        transaction: SignableTransaction(Uint8List.fromList([slot])),
        accounts: [
          TransactionAccount(
            pubkey: payer,
            signer: true,
            writable: true,
            source: TransactionAccountSource.transaction,
          ),
          TransactionAccount(
            pubkey: destination,
            signer: secondSigner,
            writable: writable,
            source: TransactionAccountSource.transaction,
          ),
        ],
      ),
      simulation: TransactionSimulation(
        contextSlot: Slot(slot + 1),
        err: err,
        fee: fee == null ? null : lamports(fee),
        logs: ['Simulation at $slot'],
        preBalances: before.map(lamports).toList(),
        postBalances: after.map(lamports).toList(),
        preTokenBalances: preTokens,
        postTokenBalances: postTokens,
      ),
    );
  }

  late _Reviewer reviewer;
  late _Signer signer;
  late _Sender sender;
  late TransactionSubmitter submitter;
  final approved = review(slot: 10);
  setUp(() {
    reviewer = _Reviewer()..result = review();
    signer = _Signer();
    sender = _Sender();
    submitter = DefaultTransactionSubmitter(
      reviewer: reviewer,
      signer: signer,
      sender: sender,
    );
  });

  Future<TransactionSubmissionResult> submit({
    TransactionReview? previous,
    List<AccountAddress>? signers,
  }) {
    return submitter.submit(
      draft: draft,
      review: previous ?? approved,
      signers: signers ?? [payer],
    );
  }

  test(
    'resolves Max again and submits only the freshly simulated message',
    () async {
      final result = await submit();
      final fresh = reviewer.result;
      expect(reviewer.drafts.single, same(draft));
      expect(signer.transactions.single, same(fresh.built.transaction));
      expect(signer.addresses, [payer]);
      expect(sender.transactions.single, same(signer.signed));
      expect(sender.slot, fresh.latestBlockhash.contextSlot);
      expect(
        result,
        TransactionSubmissionResult.submitted(
          signature: sender.signature,
          lastValidBlockHeight: fresh.latestBlockhash.lastValidBlockHeight,
        ),
      );
    },
  );

  for (final entry in {
    'resolved amount': review(amount: 96),
    'network fee': review(fee: 6),
    'resolved resource limit': review(limit: 1500),
    'account privileges': review(writable: false),
    'required signatures': review(secondSigner: true),
    'SOL change': review(after: [0, 104]),
    'account closure': review(before: [101, 10], after: [1, 105]),
    'new token balance information': review(preTokens: [], postTokens: []),
  }.entries) {
    test('requests approval before signing a change in ${entry.key}', () async {
      reviewer.result = entry.value;
      expect(
        await submit(),
        TransactionSubmissionResult.reviewRequired(entry.value),
      );
      expect(signer.transactions, isEmpty);
      expect(sender.transactions, isEmpty);
    });
  }

  test(
    'a second approval still refreshes the message before signing',
    () async {
      reviewer.result = review(amount: 90, fee: 10, after: [0, 100]);
      final changed = await submit() as TransactionReviewRequired;
      reviewer.result = review(slot: 30, amount: 90, fee: 10, after: [0, 100]);
      expect(
        await submit(previous: changed.review),
        isA<SubmittedTransaction>(),
      );
      expect(reviewer.drafts, [draft, draft]);
      expect(
        signer.transactions.single,
        same(reviewer.result.built.transaction),
      );
      expect(sender.transactions, hasLength(1));
    },
  );

  test('ignores RPC order and unrelated balance drift', () async {
    final previous = review(
      slot: 10,
      preTokens: [token(0, 20), token(1, 0)],
      postTokens: [token(0, 10), token(1, 10)],
    );
    reviewer.result = review(
      before: [100, 25],
      after: [0, 120],
      preTokens: [token(1, 5), token(0, 25)],
      postTokens: [token(0, 15), token(1, 15)],
    );
    expect(await submit(previous: previous), isA<SubmittedTransaction>());
  });

  test(
    'requires approval for changed SPL amounts, owners and missing snapshots',
    () async {
      final previous = review(
        slot: 10,
        preTokens: [token(1, 0)],
        postTokens: [token(1, 8)],
      );
      for (final fresh in [
        review(preTokens: [token(1, 0)], postTokens: [token(1, 7)]),
        review(
          preTokens: [token(1, 0)],
          postTokens: [token(1, 8, owner: destination)],
        ),
        review(
          preTokens: [token(1, 0)],
          postTokens: [token(1, 8, tokenMint: MintAccountAddress(address(9)))],
        ),
        review(preTokens: [token(1, 0)]),
      ]) {
        reviewer.result = fresh;
        expect(
          await submit(previous: previous),
          TransactionSubmissionResult.reviewRequired(fresh),
        );
      }
      expect(signer.transactions, isEmpty);
      expect(sender.transactions, isEmpty);
    },
  );

  test(
    'rejects empty, missing, unrelated and duplicate signers before key access',
    () async {
      final previous = review(slot: 10, secondSigner: true);
      reviewer.result = review(secondSigner: true);
      for (final signers in <List<AccountAddress>>[
        [],
        [payer],
        [payer, address(9)],
        [payer, payer],
      ]) {
        await expectLater(
          submit(previous: previous, signers: signers),
          throwsA(isA<TransactionSubmitSignerMismatch>()),
        );
      }
      expect(signer.transactions, isEmpty);
      expect(sender.transactions, isEmpty);
      final signers = [destination, payer];
      final pending = submit(previous: previous, signers: signers);
      signers.clear();
      expect(await pending, isA<SubmittedTransaction>());
      expect(signer.addresses, [destination, payer]);
    },
  );

  test(
    'never signs a failed simulation or a message without a fee estimate',
    () async {
      for (final fresh in [
        review(
          err: const TransactionExecutionError.transaction('AccountNotFound'),
        ),
        review(fee: null),
      ]) {
        reviewer.result = fresh;
        await expectLater(
          submit(),
          throwsA(isA<TransactionSubmitReviewFailed>()),
        );
      }
      expect(signer.transactions, isEmpty);
      expect(sender.transactions, isEmpty);
    },
  );

  test(
    'preserves simulation failure details without requesting a signature',
    () async {
      final failure = TransactionReviewExecutionFailed(
        TransactionSimulation(
          contextSlot: Slot(22),
          err: const TransactionExecutionError.transaction(
            'InsufficientFundsForFee',
          ),
          logs: const ['Failed'],
        ),
      );
      reviewer.failure = failure;
      await expectLater(
        submit(),
        throwsA(
          isA<TransactionSubmitReviewFailed>().having(
            (error) => error.cause,
            'cause',
            same(failure),
          ),
        ),
      );
      expect(signer.transactions, isEmpty);
      expect(sender.transactions, isEmpty);
    },
  );

  test('does not send after authentication is canceled', () async {
    const failure = TransactionSigningCanceled();
    signer.failure = failure;
    await expectLater(
      submit(),
      throwsA(
        isA<TransactionSubmitSigningFailed>().having(
          (error) => error.cause,
          'cause',
          same(failure),
        ),
      ),
    );
    expect(signer.transactions, hasLength(1));
    expect(sender.transactions, isEmpty);
  });

  test('does not submit a partially signed transaction', () async {
    signer.partial = true;
    await expectLater(
      submit(),
      throwsA(isA<IncompleteTransactionSignatures>()),
    );
    expect(sender.transactions, isEmpty);
  });

  for (final failure in [
    TransactionPreflightFailed(Exception()),
    TransactionSendRejected(Exception()),
    TransactionSendOutcomeUnknown(Exception()),
  ]) {
    test(
      'preserves ${failure.runtimeType} without signing or sending twice',
      () async {
        sender.failure = failure;
        await expectLater(
          submit(),
          throwsA(
            isA<TransactionSubmitSendFailed>().having(
              (error) => error.cause,
              'cause',
              same(failure),
            ),
          ),
        );
        expect(reviewer.drafts, hasLength(1));
        expect(signer.transactions, hasLength(1));
        expect(sender.transactions, hasLength(1));
      },
    );
  }
}
