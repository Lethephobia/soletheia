import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_optional_value_edit_view_state.dart';

part 'priority_fee_edit_view_model.g.dart';

@riverpod
class PriorityFeeEditViewModel extends _$PriorityFeeEditViewModel {
  @override
  TransactionOptionalValueEditViewState? build() {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    final value = draft.config.priorityFee?.value.toString() ?? '';
    return TransactionOptionalValueEditViewState(
      initialValue: value,
      value: value,
    );
  }

  void edit(String value) {
    state = state?.copyWith(value: value, invalid: false);
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final text = form.value.trim();
    final value = BigInt.tryParse(text, radix: 10);
    if (text.isNotEmpty &&
        (value == null || value.isNegative || value.bitLength > 64)) {
      state = form.copyWith(invalid: true);
      return false;
    }
    ref.read(transactionCreationViewModelProvider.notifier).updateConfig((
      config,
    ) {
      return config.copyWith(
        priorityFee: value == null ? null : Lamports(value),
      );
    });
    return true;
  }
}
