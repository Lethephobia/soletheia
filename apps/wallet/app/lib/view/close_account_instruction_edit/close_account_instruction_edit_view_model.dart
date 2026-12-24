import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../token/mint_account.dart';
import '../../token/owned_token_accounts_view_model.dart';
import '../../transaction/planned_token_accounts.dart';
import '../../transaction/transfer_checked_destination.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'close_account_balance_action.dart';
import 'close_account_instruction_edit_view_state.dart';

part 'close_account_instruction_edit_view_model.g.dart';

@riverpod
class CloseAccountInstructionEditViewModel
    extends _$CloseAccountInstructionEditViewModel {
  ProviderSubscription<AsyncValue<MintAccount?>>? _mint;
  ProviderSubscription<AsyncValue<TransferCheckedDestination?>>? _destination;

  @override
  CloseAccountInstructionEditViewState? build(
    int? index, {
    TokenAccountAddress? initialAccount,
  }) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    CloseAccountInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! CloseAccountInstructionDraft) return null;
      original = instruction;
    }

    final owner = draft.feePayer;
    final account = original?.account ?? initialAccount;
    final destination = (original?.destination ?? owner).toBase58();
    final preceding = draft.instructions
        .take(index ?? draft.instructions.length)
        .toList();
    final closed = preceding
        .whereType<CloseAccountInstructionDraft>()
        .map((item) => item.account)
        .toSet();
    // Direct links also work when the signer is a separate close authority.
    final sources = account == null
        ? ownedTokenAccountsViewModelProvider
        : accountProvider(account.value.toBase58()).select((result) {
            return result.whenData((value) {
              return <TokenAccount>[
                if (value
                    case DataAccountVariant(
                      value: TokenAccountVariant(value: final token),
                    )
                    when token.address == account &&
                        (original == null ||
                            original.tokenProgram == token.program))
                  token,
              ];
            });
          });

    AsyncValue<List<TokenAccount>> eligible(
      AsyncValue<List<TokenAccount>> result,
    ) {
      return result.whenData((tokens) {
        return [
          for (final token in tokens)
            if (token.effectiveCloseAuthority == owner &&
                !closed.contains(token.address))
              token,
        ];
      });
    }

    final planned = ref.listen(plannedTokenAccountsProvider(index), (_, next) {
      state = state?.copyWith(planned: next.value ?? const {});
    });
    final subscription = ref.listen<AsyncValue<List<TokenAccount>>>(sources, (
      _,
      next,
    ) {
      final previous = state;
      if (previous == null) return;
      final updated = previous.copyWith(accounts: eligible(next));
      state =
          previous.selected?.mint != updated.selected?.mint ||
              previous.selected?.program != updated.selected?.program ||
              previous.hasRemainingTokens != updated.hasRemainingTokens
          ? _watchMint(updated)
          : updated;
    });
    return _watchMint(
      CloseAccountInstructionEditViewState(
        owner: owner,
        planned: planned.read().value ?? const {},
        accounts: eligible(subscription.read()),
        preceding: draft.copyWith(instructions: preceding),
        initialAccount: account,
        account: account,
        initialDestination: destination,
        destination: destination,
      ),
    );
  }

  CloseAccountInstructionEditViewState _watchMint(
    CloseAccountInstructionEditViewState form,
  ) {
    _mint?.close();
    _mint = null;
    _destination?.close();
    _destination = null;
    final source = form.selected;
    if (source != null && form.hasRemainingTokens) {
      _mint = ref.listen(
        mintAccountProvider(source.mint).select((result) {
          return result.whenData((snapshot) => snapshot?.mint);
        }),
        (_, next) {
          state = state?.copyWith(mint: next);
        },
      );
    }
    return form.copyWith(
      mint: _mint?.read(),
      preferredAction: CloseAccountBalanceAction.transferChecked,
      tokenDestination: '',
      resolution: null,
      submitted: false,
    );
  }

  void selectAccount(TokenAccountAddress? value) {
    final form = state;
    if (form == null || value == null || value == form.account) return;
    state = _watchMint(form.copyWith(account: value));
  }

  void selectAction(CloseAccountBalanceAction action) {
    final form = state;
    if (form == null ||
        !form.availableActions.contains(action) ||
        form.action == action) {
      return;
    }
    _destination?.close();
    _destination = null;
    state = form.copyWith(
      preferredAction: action,
      resolution: null,
      submitted: false,
    );
    if (action == CloseAccountBalanceAction.transferChecked &&
        form.tokenDestination.isNotEmpty) {
      editTokenDestination(form.tokenDestination);
    }
  }

  void editTokenDestination(String value) {
    final form = state;
    final source = form?.selected;
    if (form == null ||
        source == null ||
        form.action != CloseAccountBalanceAction.transferChecked) {
      return;
    }
    _destination?.close();
    _destination = null;
    final input = AccountAddress.tryParse(value.trim());
    if (input != null) {
      _destination = ref.listen(
        transferCheckedDestinationProvider(
          index: index,
          input: input,
          source: source.address,
          mint: source.mint,
          tokenProgram: source.program,
        ),
        (_, next) {
          state = state?.copyWith(resolution: next);
        },
      );
    }
    state = form.copyWith(
      tokenDestination: value,
      resolution: _destination?.read(),
      submitted: false,
    );
  }

  void editDestination(String value) {
    state = state?.copyWith(destination: value, submitted: false);
  }

  bool save() {
    final form = state;
    final account = form?.selected;
    if (form == null || account == null || !form.canSubmit) return false;
    final destination = form.destinationAddress;
    final tokenDestination = form.resolution?.asData?.value;
    if (destination == null ||
        destination == account.address.value ||
        (form.action == CloseAccountBalanceAction.transferChecked &&
            tokenDestination is! ResolvedTransferCheckedDestination)) {
      state = form.copyWith(submitted: true);
      return false;
    }
    final close = CloseAccountInstructionDraft(
      tokenProgram: account.program,
      account: account.address,
      destination: destination,
      owner: form.owner,
    );
    final draft = ref.read(transactionCreationViewModelProvider.notifier);
    if (form.action == CloseAccountBalanceAction.transferChecked &&
        tokenDestination is ResolvedTransferCheckedDestination) {
      draft.saveTransferChecked(
        source: account,
        destination: tokenDestination,
        amount: form.remainingAmount!,
        decimals: form.mint!.requireValue!.decimals,
        close: close,
        index: index,
      );
    } else {
      draft.saveCloseAccount(
        account: account,
        close: close,
        burn: form.action == CloseAccountBalanceAction.burnChecked
            ? BurnCheckedInstructionDraft(
                tokenProgram: account.program,
                account: account.address,
                mint: account.mint,
                authority: account.owner,
                amount: form.remainingAmount!,
                decimals: form.mint!.requireValue!.decimals,
              )
            : null,
        index: index,
      );
    }
    return true;
  }
}
