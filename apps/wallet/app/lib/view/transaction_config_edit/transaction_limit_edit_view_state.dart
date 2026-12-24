import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_limit_mode.dart';

part 'transaction_limit_edit_view_state.freezed.dart';

@freezed
abstract class TransactionLimitEditViewState
    with _$TransactionLimitEditViewState {
  const TransactionLimitEditViewState._();

  const factory TransactionLimitEditViewState({
    required TransactionLimitMode initialMode,
    required TransactionLimitMode mode,
    required String initialValue,
    required String value,
    @Default(false) bool invalid,
  }) = _TransactionLimitEditViewState;

  factory TransactionLimitEditViewState.initial(String? fixedValue) {
    final mode = fixedValue == null
        ? TransactionLimitMode.auto
        : TransactionLimitMode.fixed;
    return TransactionLimitEditViewState(
      initialMode: mode,
      mode: mode,
      initialValue: fixedValue ?? '',
      value: fixedValue ?? '',
    );
  }

  bool get hasChanges {
    return mode != initialMode ||
        (mode == TransactionLimitMode.fixed && value != initialValue);
  }
}
