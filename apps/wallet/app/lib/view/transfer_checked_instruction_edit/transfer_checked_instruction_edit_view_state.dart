import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transaction/instruction_mint.dart';

part 'transfer_checked_instruction_edit_view_state.freezed.dart';

@freezed
abstract class TransferCheckedInstructionEditViewState
    with _$TransferCheckedInstructionEditViewState {
  const TransferCheckedInstructionEditViewState._();

  const factory TransferCheckedInstructionEditViewState({
    required AsyncValue<List<InstructionMint>> sources,
    TransferCheckedInstructionDraft? original,
    TokenAccount? initialSource,
    MintAccountAddress? mint,
    TokenAccountAddress? source,
    required String destination,
    AsyncValue<TransferCheckedDestination?>? resolution,
    @Default({})
    Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
    required String amount,
    @Default(false) bool submitted,
  }) = _TransferCheckedInstructionEditViewState;

  InstructionMint? get selected {
    return sources.value
        ?.where((item) => item.mint.address == mint)
        .firstOrNull;
  }

  TokenAccount? get sourceAccount {
    return selected?.accounts
        .where((item) => item.address == source)
        .firstOrNull;
  }

  TokenAccount? preferredSource(
    MintAccountAddress address, {
    TokenAccountAddress? source,
  }) {
    final accounts = sources.value
        ?.where((item) => item.mint.address == address)
        .firstOrNull
        ?.accounts;
    if (accounts == null) return null;
    if (source != null) {
      return accounts.where((item) => item.address == source).firstOrNull;
    }
    return accounts.where((item) => item.isAssociated).firstOrNull ??
        accounts.firstOrNull;
  }

  bool get hasChanges {
    final initial = original;
    return mint != (initial?.mint ?? initialSource?.mint) ||
        source != (initial?.source ?? initialSource?.address) ||
        destination != (initial?.destination.value.toBase58() ?? '') ||
        amount != (initial?.amount.toDecimalString(initial.decimals) ?? '');
  }

  bool get checkingDestination {
    return resolution is AsyncLoading ||
        (resolution is AsyncError &&
            resolution?.error is TransferCheckedDestinationReadFailed);
  }

  ResolvedTransferCheckedDestination? get validDestination {
    if (resolution case AsyncData(
      value: final ResolvedTransferCheckedDestination value,
    )) {
      return value;
    }
    return null;
  }

  List<AccountAddress> get plannedAddresses {
    return [
      for (final entry in planned.entries)
        if (entry.value.mint == mint &&
            entry.value.tokenProgram == selected?.mint.program &&
            entry.key != source)
          entry.key.value,
    ];
  }

  TokenAmount? get parsedAmount {
    final decimals = selected?.mint.decimals;
    if (decimals == null) return null;
    final parsed = TokenAmount.tryParse(amount.trim(), decimals);
    if (parsed == null || parsed.value == BigInt.zero) return null;
    return parsed;
  }
}
