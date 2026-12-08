import 'package:freezed_annotation/freezed_annotation.dart';

import 'instruction_stack_height_exception.dart';

part 'instruction_stack_height.freezed.dart';

/// Invocation depth, starting at one for a top-level instruction.
@Freezed(copyWith: false)
sealed class InstructionStackHeight with _$InstructionStackHeight {
  factory InstructionStackHeight(int value) = _InstructionStackHeight;

  InstructionStackHeight._(this.value) {
    if (value < 1 || value > 0xffffffff) {
      throw InstructionStackHeightOutOfRange(value);
    }
  }

  final int value;
}
