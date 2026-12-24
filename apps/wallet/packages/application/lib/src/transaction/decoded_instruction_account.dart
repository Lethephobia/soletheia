import 'package:freezed_annotation/freezed_annotation.dart';

part 'decoded_instruction_account.freezed.dart';

@Freezed(copyWith: false)
sealed class DecodedInstructionAccount with _$DecodedInstructionAccount {
  const factory DecodedInstructionAccount({
    required String name,
    @Default([]) List<String> docs,
  }) = _DecodedInstructionAccount;
}
