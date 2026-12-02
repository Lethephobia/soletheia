import 'package:freezed_annotation/freezed_annotation.dart';

import 'instruction_index_exception.dart';

part 'instruction_index.freezed.dart';

/// The zero-based index of the failing instruction in a transaction.
@Freezed(copyWith: false)
sealed class InstructionIndex with _$InstructionIndex {
  factory InstructionIndex(int value) = _InstructionIndex;

  InstructionIndex._(this.value) {
    if (value < 0 || value > 0xff) {
      throw InstructionIndexOutOfRange(value);
    }
  }

  final int value;
}
