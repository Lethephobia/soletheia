import '../account/account_address.dart';
import '../network/slot.dart';
import '../token/lamports.dart';
import 'blockhash_reader.dart';
import 'blockhash_reader_exception.dart';
import 'instruction_draft.dart';
import 'instruction_index.dart';
import 'latest_blockhash.dart';
import 'transaction_builder.dart';
import 'transaction_builder_exception.dart';
import 'transaction_config.dart';
import 'transaction_config_resolver.dart';
import 'transaction_config_resolver_exception.dart';
import 'transaction_draft.dart';
import 'transaction_draft_resolver.dart';
import 'transaction_draft_resolver_exception.dart';
import 'transaction_review.dart';
import 'transaction_reviewer.dart';
import 'transaction_reviewer_exception.dart';
import 'transaction_simulator.dart';
import 'transaction_simulator_exception.dart';
import 'transfer_checked_destination_resolver.dart';
import 'transfer_checked_destination_resolver_exception.dart';
import 'transfer_sol_amount.dart';

final class DefaultTransactionReviewer implements TransactionReviewer {
  const DefaultTransactionReviewer({
    required this.destinationResolver,
    required this.blockhashReader,
    required this.builder,
    required this.simulator,
    required this.configResolver,
    required this.draftResolver,
  });

  final TransferCheckedDestinationResolver destinationResolver;
  final BlockhashReader blockhashReader;
  final TransactionBuilder builder;
  final TransactionSimulator simulator;
  final TransactionConfigResolver configResolver;
  final TransactionDraftResolver draftResolver;

  @override
  Future<TransactionReview> review(TransactionDraft draft) async {
    try {
      if (draft.instructions.isEmpty) throw const NoTransactionInstructions();
      final invalid = await destinationResolver.firstInvalid(draft);
      if (invalid != null) throw InvalidReviewDestination(invalid);

      // Keep every account, signer and instruction in the probe message.
      // Only the unresolved SOL amounts are replaced by zero.
      final sources = <AccountAddress>{};
      final instructions = draft.instructions.map((item) {
        if (item case TransferSolInstructionDraft(
          :final source,
          amount: MaxTransferSolAmount(),
        )) {
          sources.add(source);
          return item.copyWith(
            amount: TransferSolAmount.fixed(Lamports(BigInt.zero)),
          );
        }
        return item;
      }).toList();
      final funded = await _fundedAccounts(draft, sources);
      final latest = await blockhashReader.fetchLatest();
      final initial = await _simulate(
        sources.isEmpty ? draft : draft.copyWith(instructions: instructions),
        configResolver.forSimulation(draft.config),
        latest,
        latest.contextSlot,
      );
      final config = configResolver.resolve(
        draft.config,
        simulation: initial.simulation,
      );
      final resolved = sources.isEmpty
          ? draft
          : _resolveMax(draft, initial, funded);
      if (resolved == initial.draft && config == initial.config) {
        if (initial.simulation.fee == null) throw const MissingReviewFee();
        return initial;
      }

      final result = await _simulate(
        resolved,
        config,
        latest,
        initial.simulation.contextSlot,
      );
      if (result.simulation.fee == null) throw const MissingReviewFee();
      if (sources.isNotEmpty &&
          _resolveMax(draft, result, funded) != resolved) {
        throw const ReviewMaxAmountChanged();
      }
      return result;
    } on TransferCheckedDestinationResolverException catch (error) {
      throw TransactionReviewDestinationFailed(error);
    } on BlockhashReaderException catch (error) {
      throw TransactionReviewBlockhashFailed(error);
    } on TransactionBuilderException catch (error) {
      throw TransactionReviewBuildFailed(error);
    } on TransactionSimulatorException catch (error) {
      throw TransactionReviewSimulationFailed(error);
    } on TransactionConfigResolverException catch (error) {
      throw TransactionReviewConfigFailed(error);
    } on TransactionDraftResolverException catch (error) {
      throw TransactionReviewDraftFailed(error);
    }
  }

  Future<TransactionReview> _simulate(
    TransactionDraft draft,
    TransactionConfig config,
    LatestBlockhash latest,
    Slot minContextSlot,
  ) async {
    final built = await builder.build(
      draft: draft,
      recentBlockhash: latest.blockhash,
      config: config,
    );
    final simulation = await simulator.simulate(
      built.transaction,
      minContextSlot: minContextSlot,
    );
    if (simulation.err != null) {
      throw TransactionReviewExecutionFailed(simulation);
    }
    return TransactionReview(
      draft: draft,
      config: config,
      latestBlockhash: latest,
      built: built,
      simulation: simulation,
    );
  }

  // Only the first create for an ATA can cost anything, even if the funder
  // changes. Later creates still need an explicit zero in the draft resolver.
  Future<Map<InstructionIndex, AccountAddress?>> _fundedAccounts(
    TransactionDraft draft,
    Set<AccountAddress> sources,
  ) async {
    if (sources.isEmpty ||
        !draft.instructions.whereType<CreateIdempotentInstructionDraft>().any(
          (item) => sources.contains(item.funder),
        )) {
      return const {};
    }
    final planned = await destinationResolver.planned(draft.instructions);
    final addresses = {
      for (final MapEntry(key: address, value: item) in planned.entries)
        (item.wallet, item.mint, item.tokenProgram): address.value,
    };
    final funded = <InstructionIndex, AccountAddress?>{};
    final seen = <AccountAddress>{};
    for (final (index, item) in draft.instructions.indexed) {
      if (item is! CreateIdempotentInstructionDraft) continue;
      final address = addresses[(item.wallet, item.mint, item.tokenProgram)];
      if (address == null) {
        throw MissingAccountCreationCost(InstructionIndex(index));
      }
      final first = seen.add(address);
      if (sources.contains(item.funder)) {
        funded[InstructionIndex(index)] = first ? address : null;
      }
    }
    return funded;
  }

  TransactionDraft _resolveMax(
    TransactionDraft draft,
    TransactionReview review,
    Map<InstructionIndex, AccountAddress?> funded,
  ) {
    final simulation = review.simulation;
    final fee = simulation.fee;
    if (fee == null) throw const MissingReviewFee();
    final keys = review.built.accountKeys;
    final before = simulation.preBalances;
    if (before == null || before.length != keys.length) {
      throw const InvalidReviewBalances();
    }
    final balances = {
      for (final (index, address) in keys.indexed) address: before[index],
    };
    final costs = <InstructionIndex, Lamports>{};
    if (funded.isNotEmpty) {
      final after = simulation.postBalances;
      if (after == null || after.length != keys.length) {
        throw const InvalidReviewBalances();
      }
      final changes = {
        for (final (index, address) in keys.indexed)
          address: after[index].value - before[index].value,
      };
      // Isolate the ATA top-up from SOL deposits and wrapped SOL transfers.
      void excludeTransfer(AccountAddress address, BigInt delta) {
        final change = changes[address];
        if (change == null) throw const InvalidReviewBalances();
        changes[address] = change - delta;
      }

      for (final item in review.draft.instructions) {
        switch (item) {
          case TransferSolInstructionDraft(
            :final destination,
            amount: FixedTransferSolAmount(:final lamports),
          ):
            excludeTransfer(destination, lamports.value);
          case TransferCheckedInstructionDraft(:final mint) when mint.isNative:
            excludeTransfer(item.source.value, -item.amount.value);
            excludeTransfer(item.destination.value, item.amount.value);
          default:
            continue;
        }
      }
      for (final MapEntry(key: index, value: address) in funded.entries) {
        final cost = address == null ? BigInt.zero : changes[address];
        if (cost == null || cost.isNegative) {
          throw const InvalidReviewBalances();
        }
        costs[index] = Lamports(cost);
      }
    }
    return draftResolver.resolve(
      draft,
      balances: balances,
      fee: fee,
      accountCreationCosts: costs,
    );
  }
}
