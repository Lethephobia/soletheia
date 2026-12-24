import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_limit_edit_view_state.dart';
import 'transaction_limit_mode.dart';

part 'compute_unit_limit_edit_view_model.g.dart';

@riverpod
class ComputeUnitLimitEditViewModel extends _$ComputeUnitLimitEditViewModel {
  @override
  TransactionLimitEditViewState? build() {
    final limit = ref
        .watch(transactionCreationViewModelProvider)
        .value
        ?.config
        .computeUnitLimit;
    if (limit == null) return null;
    return TransactionLimitEditViewState.initial(switch (limit) {
      AutoComputeUnitLimit() => null,
      FixedComputeUnitLimit(:final value) => value.value.toString(),
    });
  }

  void selectMode(TransactionLimitMode mode) {
    state = state?.copyWith(mode: mode, invalid: false);
  }

  void edit(String value) {
    state = state?.copyWith(value: value, invalid: false);
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final ComputeUnitLimit limit;
    switch (form.mode) {
      case TransactionLimitMode.auto:
        limit = const ComputeUnitLimit.auto();
      case TransactionLimitMode.fixed:
        final value = BigInt.tryParse(form.value.trim(), radix: 10);
        if (value == null ||
            value < BigInt.one ||
            value > ComputeUnitLimit.maximum.value) {
          state = form.copyWith(invalid: true);
          return false;
        }
        limit = ComputeUnitLimit.fixed(ComputeUnits(value));
    }
    ref.read(transactionCreationViewModelProvider.notifier).updateConfig((
      config,
    ) {
      return config.copyWith(computeUnitLimit: limit);
    });
    return true;
  }
}
