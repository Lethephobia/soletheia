import '../account/account_address.dart';
import '../token/lamports.dart';
import 'instruction_draft.dart';
import 'instruction_index.dart';
import 'transaction_draft.dart';
import 'transaction_draft_resolver.dart';
import 'transaction_draft_resolver_exception.dart';
import 'transfer_sol_amount.dart';

final class DefaultTransactionDraftResolver
    implements TransactionDraftResolver {
  const DefaultTransactionDraftResolver();

  @override
  TransactionDraft resolve(
    TransactionDraft draft, {
    required Map<AccountAddress, Lamports> balances,
    required Lamports fee,
    Map<InstructionIndex, Lamports> accountCreationCosts = const {},
  }) {
    final remaining = <AccountAddress, BigInt>{};
    for (final instruction in draft.instructions) {
      if (instruction case TransferSolInstructionDraft(
        :final source,
        :final destination,
        amount: MaxTransferSolAmount(),
      )) {
        if (source == destination) throw MaxTransferToSelf(source);
        if (remaining.containsKey(source)) throw DuplicateMaxTransfer(source);
        final balance = balances[source];
        if (balance == null) throw MissingMaxTransferBalance(source);
        final available =
            balance.value -
            (source == draft.feePayer ? fee.value : BigInt.zero);
        if (available.isNegative) throw InsufficientMaxTransferBalance(source);
        remaining[source] = available;
      }
    }
    if (remaining.isEmpty) return draft;

    // Work backwards to reserve the minimum needed after each Max. A later
    // credit cannot fund an earlier debit. Never depend on a future Max.
    final needed = {for (final source in remaining.keys) source: BigInt.zero};
    final reserve = <AccountAddress, BigInt>{};
    final costs = <int, BigInt>{};
    for (var i = draft.instructions.length - 1; i >= 0; i--) {
      switch (draft.instructions[i]) {
        case TransferSolInstructionDraft(
          :final source,
          amount: MaxTransferSolAmount(),
        ):
          reserve[source] = needed.remove(source)!;
        case TransferSolInstructionDraft(
          :final source,
          :final destination,
          amount: FixedTransferSolAmount(:final lamports),
        ):
          if (needed[destination] case final credit?) {
            needed[destination] = credit > lamports.value
                ? credit - lamports.value
                : BigInt.zero;
          }
          if (needed[source] case final debit?) {
            needed[source] = debit + lamports.value;
          }
        case CreateIdempotentInstructionDraft(:final funder):
          if (!remaining.containsKey(funder)) continue;
          final index = InstructionIndex(i);
          final cost = accountCreationCosts[index];
          if (cost == null) throw MissingAccountCreationCost(index);
          costs[i] = cost.value;
          if (needed[funder] case final debit?) {
            needed[funder] = debit + cost.value;
          }
        case TransferCheckedInstructionDraft() || MemoInstructionDraft():
          continue;
      }
    }

    void debit(AccountAddress source, BigInt amount) {
      final balance = remaining[source];
      if (balance == null) return;
      if (balance < amount) throw InsufficientMaxTransferBalance(source);
      remaining[source] = balance - amount;
    }

    // Apply prior debits and credits in execution order, including transfers
    // from a different source whose Max has already been resolved.
    final instructions = draft.instructions.toList();
    for (final (i, instruction) in draft.instructions.indexed) {
      switch (instruction) {
        case TransferSolInstructionDraft(
          :final source,
          :final destination,
          :final amount,
        ):
          final BigInt value;
          switch (amount) {
            case FixedTransferSolAmount(:final lamports):
              value = lamports.value;
            case MaxTransferSolAmount():
              value = remaining[source]! - reserve[source]!;
              if (value <= BigInt.zero) {
                throw InsufficientMaxTransferBalance(source);
              }
              instructions[i] = instruction.copyWith(
                amount: TransferSolAmount.fixed(Lamports(value)),
              );
          }
          debit(source, value);
          if (remaining[destination] case final balance?) {
            remaining[destination] = balance + value;
          }
        case CreateIdempotentInstructionDraft(:final funder):
          if (costs[i] case final cost?) debit(funder, cost);
        case TransferCheckedInstructionDraft() || MemoInstructionDraft():
          continue;
      }
    }
    return draft.copyWith(instructions: instructions);
  }
}
