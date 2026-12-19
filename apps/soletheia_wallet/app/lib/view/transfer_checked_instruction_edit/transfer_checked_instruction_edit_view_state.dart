import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'transfer_checked_source.dart';

part 'transfer_checked_instruction_edit_view_state.freezed.dart';

@freezed
abstract class TransferCheckedInstructionEditViewState
    with _$TransferCheckedInstructionEditViewState {
  const TransferCheckedInstructionEditViewState._();

  const factory TransferCheckedInstructionEditViewState({
    required AsyncValue<List<TransferCheckedSource>> sources,
    TransferCheckedInstructionDraft? original,
    MintAccountAddress? mint,
    TokenAccountAddress? source,
    required String destination,
    AsyncValue<Account?>? destinationAccount,
    required String amount,
    @Default(false) bool submitted,
  }) = _TransferCheckedInstructionEditViewState;

  TransferCheckedSource? get selected {
    return sources.value
        ?.where((item) => item.mint.address == mint)
        .firstOrNull;
  }

  TokenAccount? get sourceAccount {
    return selected?.accounts
        .where((item) => item.address == source)
        .firstOrNull;
  }

  bool get hasChanges {
    final initial = original;
    return mint != initial?.mint ||
        source != initial?.source ||
        destination != (initial?.destination.value.toBase58() ?? '') ||
        amount != (initial?.amount.toDecimalString(initial.decimals) ?? '');
  }

  bool get checkingDestination {
    return destinationAccount != null && destinationAccount is! AsyncData;
  }

  TokenAccount? get validDestination {
    if (checkingDestination) return null;
    if (destinationAccount?.value
        case DataAccountVariant(
          value: TokenAccountVariant(value: final account),
        )
        when account.mint == mint &&
            account.program == selected?.mint.program &&
            !account.frozen &&
            account.address != source &&
            account.address.value.toBase58() == destination.trim()) {
      return account;
    }
    return null;
  }

  TokenAmount? get parsedAmount {
    final decimals = selected?.mint.decimals;
    if (decimals == null) return null;
    final parsed = TokenAmount.tryParse(amount.trim(), decimals);
    if (parsed == null || parsed.value == BigInt.zero) return null;
    return parsed;
  }
}
