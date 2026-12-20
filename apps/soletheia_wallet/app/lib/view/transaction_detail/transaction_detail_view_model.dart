import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../program.dart';
import '../../transaction/transaction_account_items.dart';
import '../../transaction/transaction_by_signature.dart';
import '../../transaction/transaction_confirmation_by_signature.dart';
import '../../transaction/transaction_instruction_item.dart';
import '../../wallet_account.dart';
import '../transaction_history/transaction_history_view_model.dart';
import 'transaction_detail_view_state.dart';

part 'transaction_detail_view_model.g.dart';

@riverpod
class TransactionDetailViewModel extends _$TransactionDetailViewModel {
  @override
  AsyncValue<TransactionDetailViewState?> build(String signature) {
    final history = ref.watch(transactionHistoryViewModelProvider);
    if (!history.latest.hasValue) {
      return history.latest.whenData((_) => null);
    }
    final TransactionSignature selected;
    try {
      selected = TransactionSignature.fromBase58(signature);
    } on TransactionSignatureException {
      return const AsyncData(null);
    }
    var entry = history.entries
        .where((entry) => entry.signature == selected)
        .firstOrNull;
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    if (entry == null || query == null) return const AsyncData(null);
    final current = entry.confirmationStatus;
    if (current != TransactionConfirmationStatus.finalized) {
      final provider = transactionConfirmationBySignatureProvider(
        query,
        selected,
      );
      final confirmation = ref.watch(provider).value;
      if (confirmation case TransactionConfirmation(
        :final confirmationStatus?,
      )) {
        // A lagging status endpoint must not downgrade confirmed history.
        if (current == null || confirmationStatus.index > current.index) {
          final slot = confirmation.slot ?? entry.slot;
          final sameSlot = slot == entry.slot;
          entry = entry.copyWith(
            confirmationStatus: confirmationStatus,
            slot: slot,
            err: confirmation.err,
            blockTime: sameSlot ? entry.blockTime : null,
            transactionIndex: sameSlot ? entry.transactionIndex : null,
          );
        }
      }
    }
    final result = ref.watch(
      transactionBySignatureProvider(query, selected, entry.slot),
    );
    final transaction = result.asData?.value;
    return AsyncData(
      TransactionDetailViewState(
        entry: entry,
        transaction: result,
        accounts: transaction == null
            ? const []
            : transactionAccountItems(
                ref,
                transaction.accounts,
                transaction.meta,
              ),
        instructions: transaction == null
            ? const []
            : _instructions(transaction, query),
      ),
    );
  }

  List<TransactionInstructionItem> _instructions(
    Transaction transaction,
    WalletAccountNetworkQuery query,
  ) {
    final inner = {
      for (final group
          in transaction.meta?.innerInstructions ??
              const <TransactionInnerInstructions>[])
        group.index.value: group.instructions,
    };
    final programs = <AccountAddress, (ProgramDisplayInfo, ProgramIdl?)>{};
    TransactionInstructionItem resolve(
      List<int> callPath,
      TransactionInstruction instruction, {
      int? innerIndex,
    }) {
      final programId = transaction
          .accountAt(instruction.programIdIndex)
          .pubkey;
      final (program, idl) = programs.putIfAbsent(programId, () {
        final address = programId.toBase58();
        final info = ref.watch(programDisplayInfoProvider(address));
        final idl = ref
            .watch(
              programIdlProvider(
                address,
                cluster: query.cluster,
                endpoint: query.endpoint,
              ),
            )
            .value;
        return (info, idl);
      });
      return TransactionInstructionItem(
        callPath: callPath,
        innerIndex: innerIndex,
        computeUnitsConsumed: transaction
            .meta
            ?.instructionComputeUnits[(callPath.first, innerIndex)],
        programId: programId,
        program: program,
        idl: idl,
        instructionName: instruction.resolveName(
          programId: programId,
          idl: idl,
        ),
        instruction: instruction,
      );
    }

    final items = <TransactionInstructionItem>[];
    for (final (index, instruction) in transaction.instructions.indexed) {
      items.add(resolve([index], instruction));
      final children = inner[index];
      if (children == null) continue;
      final paths = _innerCallPaths(index, children);
      for (final (innerIndex, child) in children.indexed) {
        items.add(resolve(paths[innerIndex], child, innerIndex: innerIndex));
      }
    }
    return items;
  }

  List<List<int>> _innerCallPaths(
    int index,
    List<TransactionInstruction> calls,
  ) {
    final paths = <List<int>>[];
    final path = [index];
    for (final call in calls) {
      final depth = call.stackHeight?.value;
      if (depth == null || depth < 2 || depth > path.length + 1) {
        // Without a complete stack trace, only the outer instruction is known.
        return [
          for (var i = 0; i < calls.length; i++) [index, i],
        ];
      }
      if (depth == path.length + 1) {
        path.add(0);
      } else {
        path.length = depth;
        path[depth - 1]++;
      }
      paths.add(List.of(path));
    }
    return paths;
  }
}
