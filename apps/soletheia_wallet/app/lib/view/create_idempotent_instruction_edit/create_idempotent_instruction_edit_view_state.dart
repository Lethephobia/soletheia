import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transaction/instruction_mint.dart';

part 'create_idempotent_instruction_edit_view_state.freezed.dart';

@freezed
abstract class CreateIdempotentInstructionEditViewState
    with _$CreateIdempotentInstructionEditViewState {
  const CreateIdempotentInstructionEditViewState._();

  const factory CreateIdempotentInstructionEditViewState({
    required AccountAddress funder,
    CreateIdempotentInstructionDraft? original,
    required String wallet,
    required String mint,
    required List<InstructionMint> mints,
    AsyncValue<({MintAccount mint, TokenDisplayInfo info})?>? mintAccount,
    @Default(false) bool submitted,
  }) = _CreateIdempotentInstructionEditViewState;

  List<InstructionMint> get mintSuggestions {
    final input = mint.trim();
    if (input.isEmpty) return mints;
    if (AccountAddress.tryParse(input) != null) return const [];
    final query = input.toLowerCase();
    return mints.where((item) {
      return item.mint.address.value.toBase58().contains(input) ||
          (item.info.symbol?.value.toLowerCase().contains(query) ?? false) ||
          (item.info.name?.value.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  bool get hasChanges {
    return wallet != (original?.wallet.toBase58() ?? '') ||
        mint != (original?.mint.value.toBase58() ?? '');
  }

  AccountAddress? get walletAddress => AccountAddress.tryParse(wallet.trim());

  bool get checkingMint => mintAccount != null && mintAccount is! AsyncData;

  ({MintAccount mint, TokenDisplayInfo info})? get validMint {
    final account = mintAccount?.asData?.value;
    return account?.mint.address.value.toBase58() == mint.trim()
        ? account
        : null;
  }
}
