import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_optional_value_edit_view_state.dart';

part 'heap_size_edit_view_model.g.dart';

@riverpod
class HeapSizeEditViewModel extends _$HeapSizeEditViewModel {
  @override
  TransactionOptionalValueEditViewState? build() {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    final value = draft.config.heapSize?.value.toString() ?? '';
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
    final value = int.tryParse(text, radix: 10);
    if (text.isNotEmpty &&
        (value == null ||
            value < 32 * 1024 ||
            value > 256 * 1024 ||
            value % 1024 != 0)) {
      state = form.copyWith(invalid: true);
      return false;
    }
    ref.read(transactionCreationViewModelProvider.notifier).updateConfig((
      config,
    ) {
      return config.copyWith(
        heapSize: value == null ? null : TransactionByteSize(value),
      );
    });
    return true;
  }
}
