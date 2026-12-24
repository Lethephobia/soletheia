import 'package:freezed_annotation/freezed_annotation.dart';

import 'custom_program_error_code_exception.dart';

part 'custom_program_error_code.freezed.dart';

/// The unsigned 32-bit error code returned by a Solana program.
@Freezed(copyWith: false)
sealed class CustomProgramErrorCode with _$CustomProgramErrorCode {
  factory CustomProgramErrorCode(int value) = _CustomProgramErrorCode;

  CustomProgramErrorCode._(this.value) {
    if (value < 0 || value > 0xffffffff) {
      throw CustomProgramErrorCodeOutOfRange(value);
    }
  }

  final int value;
}
