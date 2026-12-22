import 'package:freezed_annotation/freezed_annotation.dart';

part 'memo_instruction_edit_view_state.freezed.dart';

@freezed
abstract class MemoInstructionEditViewState
    with _$MemoInstructionEditViewState {
  const MemoInstructionEditViewState._();

  const factory MemoInstructionEditViewState({
    required String original,
    required String message,
    @Default(false) bool submitted,
  }) = _MemoInstructionEditViewState;

  bool get hasChanges => message != original;

  bool get invalidMessage => submitted && message.trim().isEmpty;
}
