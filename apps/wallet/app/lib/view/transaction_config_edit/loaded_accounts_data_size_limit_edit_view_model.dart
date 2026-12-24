import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_limit_edit_view_state.dart';
import 'transaction_limit_mode.dart';

part 'loaded_accounts_data_size_limit_edit_view_model.g.dart';

@riverpod
class LoadedAccountsDataSizeLimitEditViewModel
    extends _$LoadedAccountsDataSizeLimitEditViewModel {
  @override
  TransactionLimitEditViewState? build() {
    final limit = ref
        .watch(transactionCreationViewModelProvider)
        .value
        ?.config
        .loadedAccountsDataSizeLimit;
    if (limit == null) return null;
    return TransactionLimitEditViewState.initial(switch (limit) {
      AutoLoadedAccountsDataSizeLimit() => null,
      FixedLoadedAccountsDataSizeLimit(:final value) => value.value.toString(),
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
    final LoadedAccountsDataSizeLimit limit;
    switch (form.mode) {
      case TransactionLimitMode.auto:
        limit = const LoadedAccountsDataSizeLimit.auto();
      case TransactionLimitMode.fixed:
        final value = int.tryParse(form.value.trim(), radix: 10);
        if (value == null ||
            value < 1 ||
            value > LoadedAccountsDataSizeLimit.maximum.value) {
          state = form.copyWith(invalid: true);
          return false;
        }
        limit = LoadedAccountsDataSizeLimit.fixed(TransactionByteSize(value));
    }
    ref.read(transactionCreationViewModelProvider.notifier).updateConfig((
      config,
    ) {
      return config.copyWith(loadedAccountsDataSizeLimit: limit);
    });
    return true;
  }
}
