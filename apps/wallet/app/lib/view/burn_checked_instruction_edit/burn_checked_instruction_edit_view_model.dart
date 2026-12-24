import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'burn_checked_accounts.dart';
import 'burn_checked_instruction_edit_view_state.dart';

part 'burn_checked_instruction_edit_view_model.g.dart';

@riverpod
class BurnCheckedInstructionEditViewModel
    extends _$BurnCheckedInstructionEditViewModel {
  @override
  BurnCheckedInstructionEditViewState? build(
    int? index, {
    MintAccountAddress? initialMint,
    TokenAccountAddress? initialAccount,
  }) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    BurnCheckedInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! BurnCheckedInstructionDraft) return null;
      original = instruction;
    }
    final preceding = index == null
        ? draft
        : draft.copyWith(instructions: draft.instructions.take(index).toList());
    final choices = burnCheckedAccountsProvider(
      preceding,
      initialMint: initialMint,
      initialAccount: initialAccount,
      original: original,
    );
    BurnCheckedInstructionEditViewState preselect(
      BurnCheckedInstructionEditViewState form,
    ) {
      if (initialMint == null || form.account != null) return form;
      final accounts = form.accounts.value;
      if (accounts == null || accounts.isEmpty) return form;
      final preferred =
          accounts.where((item) => item.account.isAssociated).firstOrNull ??
          accounts.first;
      final address = preferred.account.address;
      return form.copyWith(initialAccount: address, account: address);
    }

    final subscription = ref.listen(choices, (_, next) {
      final form = state;
      if (form == null) return;
      state = preselect(form.copyWith(accounts: next));
    });
    final address = original?.account ?? initialAccount;
    final amount = original?.amount.toDecimalString(original.decimals) ?? '';
    return preselect(
      BurnCheckedInstructionEditViewState(
        accounts: subscription.read(),
        initialAccount: address,
        account: address,
        initialAmount: amount,
        amount: amount,
      ),
    );
  }

  void selectAccount(TokenAccountAddress? address) {
    final form = state;
    if (form == null || address == null || address == form.account) return;
    state = form.copyWith(
      account: address,
      amount: '',
      maxSelected: false,
      submitted: false,
    );
  }

  void editAmount(String value) {
    state = state?.copyWith(amount: value, submitted: false);
  }

  void toggleMax() {
    final form = state;
    final source = form?.selected;
    if (form == null || source == null) return;
    state = form.copyWith(
      amount: form.maxSelected
          ? ''
          : source.available.toDecimalString(source.mint.decimals),
      maxSelected: !form.maxSelected,
      submitted: false,
    );
  }

  bool save() {
    final form = state;
    final source = form?.selected;
    if (form == null ||
        source == null ||
        form.accounts.hasError ||
        form.accounts.isLoading) {
      return false;
    }
    final amount = form.parsedAmount;
    if (amount == null) {
      state = form.copyWith(submitted: true);
      return false;
    }
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .saveBurnChecked(
          account: source.account,
          amount: amount,
          decimals: source.mint.decimals,
          index: index,
        );
    return true;
  }
}
