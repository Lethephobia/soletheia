import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

class _Destinations extends Fake implements TransferCheckedDestinationResolver {
  final creations = <TokenAccountAddress, CreateIdempotentInstructionDraft>{};
  final validated = <TransactionDraft>[];
  InstructionIndex? invalid;

  @override
  Future<InstructionIndex?> firstInvalid(TransactionDraft draft) async {
    validated.add(draft);
    return invalid;
  }

  @override
  Future<Map<TokenAccountAddress, CreateIdempotentInstructionDraft>> planned(
    Iterable<InstructionDraft> instructions,
  ) async {
    return creations;
  }
}

class _BlockhashReader implements BlockhashReader {
  int calls = 0;
  final latest = LatestBlockhash(
    blockhash: Blockhash(Uint8List(32)..last = 17),
    lastValidBlockHeight: BlockHeight(BigInt.from(300)),
    contextSlot: Slot(10),
  );

  @override
  Future<LatestBlockhash> fetchLatest() async {
    calls++;
    return latest;
  }
}

class _Builder implements TransactionBuilder {
  final drafts = <TransactionDraft>[];
  final hashes = <Blockhash>[];
  final configs = <TransactionConfig>[];
  final results = <BuiltTransaction>[];
  final keys = <AccountAddress>[];

  @override
  Future<BuiltTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  }) async {
    drafts.add(draft);
    configs.add(config);
    hashes.add(recentBlockhash);
    final built = BuiltTransaction(
      transaction: SignableTransaction(Uint8List.fromList([drafts.length])),
      accounts: [
        for (final key in keys)
          TransactionAccount(
            pubkey: key,
            signer: key == draft.feePayer,
            writable: true,
            source: TransactionAccountSource.transaction,
          ),
      ],
    );
    results.add(built);
    return built;
  }
}

class _Simulator implements TransactionSimulator {
  final responses = <TransactionSimulation>[];
  final transactions = <SignableTransaction>[];
  final slots = <Slot>[];

  @override
  Future<TransactionSimulation> simulate(
    SignableTransaction transaction, {
    required Slot minContextSlot,
  }) async {
    transactions.add(transaction);
    slots.add(minContextSlot);
    if (responses.isEmpty) throw TransactionSimulationFailed(Exception());
    return responses.removeAt(0);
  }
}

void main() {
  AccountAddress address(int i) => AccountAddress(Uint8List(32)..last = i);
  Lamports lamports(int value) => Lamports(BigInt.from(value));
  final payer = address(1);
  final recipient = address(2);
  final source = address(3);
  final ata = TokenAccountAddress(address(4));
  final mint = MintAccountAddress(
    AccountAddress.fromBase58('So11111111111111111111111111111111111111112'),
  );
  final create = CreateIdempotentInstructionDraft(
    funder: payer,
    wallet: recipient,
    tokenProgram: TokenProgram.original,
    mint: mint,
  );
  final checked = TransferCheckedInstructionDraft(
    tokenProgram: TokenProgram.original,
    source: TokenAccountAddress(address(5)),
    destination: ata,
    mint: mint,
    authority: payer,
    amount: TokenAmount(BigInt.from(30)),
    decimals: TokenDecimals(9),
  );
  final max = TransferSolInstructionDraft(
    source: payer,
    destination: recipient,
    amount: const TransferSolAmount.max(),
  );
  TransferSolInstructionDraft fixed(int amount) {
    return max.copyWith(amount: TransferSolAmount.fixed(lamports(amount)));
  }

  TransactionDraft draft(
    List<InstructionDraft> items, {
    TransactionConfigDraft? config,
  }) {
    return TransactionDraft(
      feePayer: payer,
      instructions: items,
      config: config,
    );
  }

  TransactionSimulation simulation({
    int slot = 11,
    int? fee = 5,
    List<int>? before,
    List<int>? after,
    TransactionExecutionError? err,
  }) {
    return TransactionSimulation(
      contextSlot: Slot(slot),
      err: err,
      fee: fee == null ? null : lamports(fee),
      unitsConsumed: ComputeUnits(BigInt.from(100)),
      loadedAccountsDataSize: TransactionByteSize(101),
      preBalances: before?.map(lamports).toList(),
      postBalances: after?.map(lamports).toList(),
    );
  }

  late _Destinations destinations;
  late _BlockhashReader hashes;
  late _Builder builder;
  late _Simulator simulator;
  late TransactionReviewer reviewer;

  setUp(() {
    destinations = _Destinations();
    hashes = _BlockhashReader();
    builder = _Builder()..keys.addAll([payer, recipient]);
    simulator = _Simulator();
    reviewer = DefaultTransactionReviewer(
      destinationResolver: destinations,
      blockhashReader: hashes,
      builder: builder,
      simulator: simulator,
      configResolver: DefaultTransactionConfigResolver(),
      draftResolver: const DefaultTransactionDraftResolver(),
    );
  });

  test(
    'validates before fetching a blockhash and preserves the failing index',
    () async {
      await expectLater(
        reviewer.review(draft([])),
        throwsA(
          isA<TransactionReviewBuildFailed>().having(
            (e) => e.cause,
            'cause',
            isA<NoTransactionInstructions>(),
          ),
        ),
      );
      destinations.invalid = InstructionIndex(1);
      final input = draft([fixed(2), checked, create]);
      await expectLater(
        reviewer.review(input),
        throwsA(
          isA<InvalidReviewDestination>().having(
            (e) => e.index,
            'index',
            InstructionIndex(1),
          ),
        ),
      );
      expect(destinations.validated, [input]);
      expect(hashes.calls, 0);
      expect(builder.drafts, isEmpty);
    },
  );

  test('returns only the final simulated bytes, limits, fee and blockhash lifetime', () async {
    final config = TransactionConfigDraft(
      computeUnitLimit: ComputeUnitLimit.fixed(ComputeUnits(BigInt.from(200))),
      priorityFee: lamports(2),
    );
    final input = draft([fixed(30)], config: config);
    final finalSimulation = simulation(slot: 14, fee: 7);
    simulator.responses.addAll([simulation(slot: 12), finalSimulation]);
    final result = await reviewer.review(input);
    expect(hashes.calls, 1);
    expect(builder.hashes, [hashes.latest.blockhash, hashes.latest.blockhash]);
    expect(simulator.slots, [Slot(10), Slot(12)]);
    expect(
      builder.configs.first.loadedAccountsDataSizeLimit,
      LoadedAccountsDataSizeLimit.maximum,
    );
    expect(
      result.config,
      TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.from(200)),
        loadedAccountsDataSizeLimit: TransactionByteSize(112),
        priorityFee: lamports(2),
      ),
    );
    expect(result.config, builder.configs.last);
    expect(result.latestBlockhash, hashes.latest);
    expect(result.simulation, same(finalSimulation));
    expect(result.built, same(builder.results.last));
    expect(
      simulator.transactions,
      builder.results.map((item) => item.transaction),
    );
    expect(result.draft, input);
  });

  test('only simulates once when all limits and amounts are fixed', () async {
    final config = TransactionConfigDraft(
      computeUnitLimit: ComputeUnitLimit.fixed(ComputeUnits(BigInt.from(200))),
      loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(
        TransactionByteSize(4096),
      ),
    );
    simulator.responses.add(simulation());
    final result = await reviewer.review(draft([create], config: config));
    expect(result.built, same(builder.results.single));
    expect(simulator.transactions, hasLength(1));
  });

  test('resolves Max for multiple sources in message order and charges the payer once', () async {
    builder.keys.add(source);
    final input = draft([max, fixed(10), max.copyWith(source: source)]);
    simulator.responses.addAll([
      simulation(before: [100, 0, 50]),
      simulation(before: [100, 0, 50]),
    ]);
    final result = await reviewer.review(input);
    expect(builder.drafts.first.instructions, [
      fixed(0),
      fixed(10),
      fixed(0).copyWith(source: source),
    ]);
    expect(result.draft.instructions, [
      fixed(85),
      fixed(10),
      fixed(50).copyWith(source: source),
    ]);
    expect(input.instructions.first, max);
    expect(result.draft, builder.drafts.last);
  });

  final close = CloseAccountInstructionDraft(
    tokenProgram: TokenProgram.original,
    account: ata,
    destination: payer,
    owner: payer,
  );

  test('rechecks the close refund against the final simulation', () async {
    builder.keys.add(ata.value);
    simulator.responses.addAll([
      simulation(before: [100, 0, 20], after: [115, 0, 0]),
      simulation(before: [100, 0, 21], after: [1, 115, 0]),
    ]);
    await expectLater(
      reviewer.review(draft([close, max])),
      throwsA(isA<ReviewMaxAmountChanged>()),
    );
    expect(builder.drafts.first.instructions, [close, fixed(0)]);
    expect(builder.drafts.last.instructions, [close, fixed(115)]);
  });

  test('reserves the full cost of recreating a closed ATA', () async {
    builder.keys.add(ata.value);
    destinations.creations[ata] = create;
    simulator.responses.addAll([
      simulation(before: [100, 0, 27], after: [102, 0, 20]),
      simulation(before: [100, 0, 27], after: [0, 102, 20]),
    ]);
    final result = await reviewer.review(draft([close, max, create]));
    expect(result.draft.instructions, [close, fixed(102), create]);
  });

  test(
    'does not infer an intermediate ATA cost from the net balance',
    () async {
      builder.keys.add(ata.value);
      destinations.creations[ata] = create;
      simulator.responses.addAll([
        simulation(before: [100, 0, 0], after: [95, 0, 0]),
        simulation(before: [100, 0, 0]),
      ]);
      await expectLater(
        reviewer.review(draft([create, max, close])),
        throwsA(isA<InvalidReviewBalances>()),
      );
    },
  );

  test(
    'accounts for temporary ATA funding on the correct side of Max',
    () async {
      builder.keys.add(ata.value);
      destinations.creations[ata] = create;
      for (final closeFirst in [true, false]) {
        final expected = closeFirst ? 95 : 75;
        final before = [100, 0, 0];
        simulator.responses.addAll([
          simulation(before: before, after: [95, 0, 0]),
          simulation(before: before, after: [75, 0, 20]),
          simulation(before: before, after: [95 - expected, expected, 0]),
          simulation(
            before: before,
            after: closeFirst ? [75, 0, 20] : [0, 75, 20],
          ),
        ]);
        final input = draft(
          closeFirst ? [create, close, max] : [create, max, close],
        );
        final result = await reviewer.review(input);
        expect(result.draft.instructions[closeFirst ? 2 : 1], fixed(expected));
        expect(
          builder.drafts.last.instructions,
          result.draft.instructions.takeWhile((item) => item != close),
        );
      }
    },
  );

  test('isolates ATA costs from SOL and wrapped SOL, counting repeated creates once', () async {
    builder.keys.addAll([ata.value, checked.source.value]);
    destinations.creations[ata] = create;
    final deposit = fixed(10).copyWith(destination: ata.value);
    final input = draft([create, create, deposit, checked, max]);
    for (final rent in [20, 0]) {
      final before = [100, 0, 20 - rent, 50];
      simulator.responses.addAll([
        simulation(before: before, after: [85 - rent, 0, 60, 20]),
        simulation(before: before, after: [0, 85 - rent, 60, 20]),
      ]);
      final result = await reviewer.review(input);
      expect(result.draft.instructions.last, fixed(85 - rent));
    }
  });

  test('reserves ATA funding only for the first funder', () async {
    builder.keys.addAll([ata.value, source]);
    final other = create.copyWith(funder: source);
    destinations.creations[ata] = create;
    simulator.responses.addAll([
      simulation(before: [100, 0, 0, 50], after: [95, 0, 20, 30]),
      simulation(before: [100, 0, 0, 50], after: [0, 95, 20, 30]),
    ]);
    final result = await reviewer.review(draft([other, create, max]));
    expect(result.draft.instructions.last, fixed(95));
  });

  test(
    'will not assume a missing or inconsistent creation cost is zero',
    () async {
      builder.keys.add(ata.value);
      destinations.creations[ata] = create;
      for (final after in [
        null,
        [95, 0],
        [95, 0, 1],
      ]) {
        simulator.responses.add(simulation(before: [100, 0, 2], after: after));
        await expectLater(
          reviewer.review(draft([create, max])),
          throwsA(isA<InvalidReviewBalances>()),
        );
      }
    },
  );

  test('rejects a changed Max after the final simulation', () async {
    simulator.responses.addAll([
      simulation(before: [100, 0]),
      simulation(before: [99, 0]),
    ]);
    await expectLater(
      reviewer.review(draft([max])),
      throwsA(isA<ReviewMaxAmountChanged>()),
    );
  });

  test(
    'does not invent fees, balances or missing automatic measurements',
    () async {
      simulator.responses.add(simulation(fee: null, before: [100, 0]));
      await expectLater(
        reviewer.review(draft([max])),
        throwsA(isA<MissingReviewFee>()),
      );
      simulator.responses.add(simulation(before: [100]));
      await expectLater(
        reviewer.review(draft([max])),
        throwsA(isA<InvalidReviewBalances>()),
      );
      simulator.responses.add(
        TransactionSimulation(contextSlot: Slot(11), err: null),
      );
      await expectLater(
        reviewer.review(draft([fixed(5)])),
        throwsA(
          isA<TransactionReviewConfigFailed>().having(
            (e) => e.cause,
            'cause',
            isA<MissingUnitsConsumed>(),
          ),
        ),
      );
      simulator.responses.addAll([simulation(), simulation(fee: null)]);
      await expectLater(
        reviewer.review(draft([fixed(5)])),
        throwsA(isA<MissingReviewFee>()),
      );
    },
  );

  test(
    'preserves execution failures and logs from either simulation',
    () async {
      final failure = TransactionSimulation(
        contextSlot: Slot(12),
        err: const TransactionExecutionError.transaction('AccountNotFound'),
        logs: const ['failed'],
      );
      for (final finalPass in [false, true]) {
        simulator.responses.addAll([if (finalPass) simulation(), failure]);
        await expectLater(
          reviewer.review(draft([fixed(1)])),
          throwsA(
            isA<TransactionReviewExecutionFailed>().having(
              (e) => e.simulation,
              'simulation',
              same(failure),
            ),
          ),
        );
      }
    },
  );

  test('distinguishes RPC failure from an insufficient Max balance', () async {
    await expectLater(
      reviewer.review(draft([max])),
      throwsA(isA<TransactionReviewSimulationFailed>()),
    );
    simulator.responses.add(simulation(before: [5, 0]));
    await expectLater(
      reviewer.review(draft([max])),
      throwsA(
        isA<TransactionReviewDraftFailed>().having(
          (e) => e.cause,
          'cause',
          isA<InsufficientMaxTransferBalance>(),
        ),
      ),
    );
  });
}
