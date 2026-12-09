import 'package:freezed_annotation/freezed_annotation.dart';

part 'instruction_log_range.freezed.dart';

/// Half-open range in the transaction log, including all child invocations.
@Freezed(copyWith: false)
sealed class InstructionLogRange with _$InstructionLogRange {
  const InstructionLogRange._();

  const factory InstructionLogRange({
    required int start,
    required int end,
    @Default(false) bool truncated,
  }) = _InstructionLogRange;

  static const truncationMarker = 'Log truncated';

  List<String> messages(List<String> log) {
    return [
      ...log.getRange(start, end),
      if (truncated) truncationMarker,
    ];
  }
}
