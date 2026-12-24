import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_optional_value_edit_view_state.freezed.dart';

@freezed
abstract class TransactionOptionalValueEditViewState
    with _$TransactionOptionalValueEditViewState {
  const TransactionOptionalValueEditViewState._();

  const factory TransactionOptionalValueEditViewState({
    required String initialValue,
    required String value,
    @Default(false) bool invalid,
  }) = _TransactionOptionalValueEditViewState;

  bool get hasChanges => value != initialValue;
}
