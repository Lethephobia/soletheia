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
    Map<InstructionIndex, AccountAddress> createdAccounts = const {},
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
    final closing = <AccountAddress>{};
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
          final index = InstructionIndex(i);
          if (!remaining.containsKey(funder) &&
              !createdAccounts.containsKey(index)) {
            continue;
          }
          final cost = accountCreationCosts[index];
          if (cost == null) throw MissingAccountCreationCost(index);
          costs[i] = cost.value;
          if (needed[funder] case final debit?) {
            needed[funder] = debit + cost.value;
          }
        case CloseAccountInstructionDraft(:final account, :final destination):
          // Walking backwards, only a Max already encountered can spend this
          // refund. A close may also pay into another account closed later.
          if (reserve.containsKey(destination) ||
              closing.contains(destination)) {
            closing.add(account.value);
          }
        case TransferCheckedInstructionDraft() ||
            MplCoreTransferV1InstructionDraft() ||
            BurnCheckedInstructionDraft() ||
            MemoInstructionDraft():
          continue;
      }
    }

    // A close returns every lamport, including the reserve and any remaining
    // wrapped SOL. Track changes to these balances until the close executes.
    for (final address in closing) {
      final balance = balances[address];
      if (balance == null) throw MissingMaxTransferBalance(address);
      remaining[address] = balance.value;
    }

    void debit(AccountAddress source, BigInt amount) {
      final balance = remaining[source];
      if (balance == null) return;
      if (balance < amount) throw InsufficientMaxTransferBalance(source);
      remaining[source] = balance - amount;
    }

    void credit(AccountAddress destination, BigInt amount) {
      if (remaining[destination] case final balance?) {
        remaining[destination] = balance + amount;
      }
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
          credit(destination, value);
        case CreateIdempotentInstructionDraft(:final funder):
          if (costs[i] case final cost?) {
            debit(funder, cost);
            if (createdAccounts[InstructionIndex(i)] case final address?) {
              credit(address, cost);
            }
          }
        case TransferCheckedInstructionDraft(
          :final source,
          :final destination,
          :final mint,
          :final amount,
        ):
          if (mint.isNative) {
            debit(source.value, amount.value);
            credit(destination.value, amount.value);
          }
        case CloseAccountInstructionDraft(:final account, :final destination):
          if (remaining[account.value] case final refund?) {
            remaining[account.value] = BigInt.zero;
            credit(destination, refund);
          }
        case MplCoreTransferV1InstructionDraft() ||
            BurnCheckedInstructionDraft() ||
            MemoInstructionDraft():
          continue;
      }
    }
    return draft.copyWith(instructions: instructions);
  }
}
