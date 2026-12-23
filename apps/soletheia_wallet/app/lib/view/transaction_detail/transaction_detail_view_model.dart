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
  (WalletAccountNetworkQuery, TransactionHistoryEntry)? _selectedEntry;

  @override
  AsyncValue<TransactionDetailViewState?> build(
    String signature, {
    AccountAddress? historyAddress,
  }) {
    final history = ref.watch(
      transactionHistoryViewModelProvider(historyAddress: historyAddress),
    );
    final TransactionSignature selected;
    try {
      selected = TransactionSignature.fromBase58(signature);
    } on TransactionSignatureException {
      return const AsyncData(null);
    }
    final submission = history.lastSubmission;
    final submitted = submission?.signature == selected
        ? submission?.confirmation
        : null;
    if (submitted == null && !history.latest.hasValue) {
      return history.latest.whenData((_) => null);
    }
    var entry = history.entries
        .where((entry) => entry.signature == selected)
        .firstOrNull;
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    if (query == null) return const AsyncData(null);
    // Refreshing a busy account can move the open detail outside the latest page.
    if (historyAddress != null) {
      if (entry != null) {
        _selectedEntry = (query, entry);
      } else if (_selectedEntry case (final previousQuery, final previous)
          when previousQuery == query) {
        entry = previous;
      }
    }
    if (entry == null && submitted == null) {
      return const AsyncData(null);
    }
    // Use the confirmation received in Review until the history catches up.
    var confirmation = submitted;
    if (entry?.confirmationStatus != TransactionConfirmationStatus.finalized &&
        submitted?.confirmationStatus !=
            TransactionConfirmationStatus.finalized) {
      final live = ref
          .watch(transactionConfirmationBySignatureProvider(query, selected))
          .value;
      if (live?.confirmationStatus case final status?
          when status.index >= (submitted?.confirmationStatus?.index ?? 0)) {
        confirmation = live;
      }
    }
    final current = entry?.confirmationStatus;
    if (confirmation case TransactionConfirmation(:final confirmationStatus?)
        when current == null || confirmationStatus.index > current.index) {
      final slot = confirmation.slot ?? entry?.slot;
      if (slot != null) {
        final sameSlot = entry?.slot == slot;
        entry = TransactionHistoryEntry(
          signature: selected,
          slot: slot,
          confirmationStatus: confirmationStatus,
          err: confirmation.err,
          memos: entry?.memos ?? const [],
          blockTime: sameSlot ? entry?.blockTime : null,
          transactionIndex: sameSlot ? entry?.transactionIndex : null,
        );
      }
    }
    final result = ref.watch(
      transactionBySignatureProvider(query, selected, entry?.slot),
    );
    final transaction = result.asData?.value;
    if (entry == null) {
      // The submitted transaction can be confirmed before the history stream
      // catches up. getTransaction uses confirmed commitment.
      if (transaction == null) return result.whenData((_) => null);
      if (transaction.signature != selected ||
          transaction.feePayer.pubkey != query.address) {
        return const AsyncData(null);
      }
      entry = TransactionHistoryEntry(
        signature: selected,
        slot: transaction.slot,
        blockTime: transaction.blockTime,
        confirmationStatus: confirmation?.confirmationStatus,
        err: transaction.meta?.err ?? confirmation?.err,
      );
    }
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
