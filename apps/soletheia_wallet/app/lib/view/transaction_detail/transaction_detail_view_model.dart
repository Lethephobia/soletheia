import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../program.dart';
import '../../transaction/transaction_by_signature.dart';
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
    final entry = history.entries
        .where((entry) => entry.signature == selected)
        .firstOrNull;
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .asData
        ?.value;
    if (entry == null || query == null) return const AsyncData(null);
    final result = ref.watch(transactionBySignatureProvider(query, selected));
    final transaction = result.asData?.value;
    if (transaction != null) {
      // Acquire all keys together, including offscreen rows. Row ViewModels and
      // instruction details read these same providers and handle value changes.
      for (final key
          in transaction.accounts.map((account) => account.pubkey).toSet()) {
        ref.watch(accountProvider(key.toBase58()).select((_) => null));
      }
    }
    return AsyncData(
      TransactionDetailViewState(
        entry: entry,
        transaction: result,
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
      int index,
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
        index: index,
        innerIndex: innerIndex,
        computeUnitsConsumed:
            transaction.meta?.instructionComputeUnits[(index, innerIndex)],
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

    return [
      for (final (index, instruction) in transaction.instructions.indexed) ...[
        resolve(index, instruction),
        if (inner[index] case final children?)
          for (final (childIndex, child) in children.indexed)
            resolve(index, child, innerIndex: childIndex),
      ],
    ];
  }
}
