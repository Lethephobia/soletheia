import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'decoded_instruction_value.freezed.dart';

@Freezed(copyWith: false)
sealed class DecodedInstructionValue with _$DecodedInstructionValue {
  const DecodedInstructionValue._();

  const factory DecodedInstructionValue.integer(BigInt value) =
      IntegerInstructionValue;

  const factory DecodedInstructionValue.floatingPoint(double value) =
      FloatingPointInstructionValue;

  const factory DecodedInstructionValue.boolean(bool value) =
      BooleanInstructionValue;

  const factory DecodedInstructionValue.string(String value) =
      StringInstructionValue;

  const factory DecodedInstructionValue.publicKey(AccountAddress value) =
      PublicKeyInstructionValue;

  const factory DecodedInstructionValue.none() = AbsentInstructionValue;

  const factory DecodedInstructionValue.array(
    List<DecodedInstructionValue> items,
  ) = ArrayInstructionValue;

  const factory DecodedInstructionValue.structure(
    Map<String, DecodedInstructionValue> fields,
  ) = StructInstructionValue;

  Object? toJsonValue() {
    return switch (this) {
      // Preserve integers outside JavaScript's exact range in JSON.
      IntegerInstructionValue(:final value) =>
        value.abs().bitLength <= 53 ? value.toInt() : value.toString(),
      FloatingPointInstructionValue(:final value) => value,
      BooleanInstructionValue(:final value) => value,
      StringInstructionValue(:final value) => value,
      PublicKeyInstructionValue(:final value) => value.toBase58(),
      AbsentInstructionValue() => null,
      ArrayInstructionValue(:final items) => [
        for (final item in items) item.toJsonValue(),
      ],
      StructInstructionValue(:final fields) => {
        for (final entry in fields.entries)
          entry.key: entry.value.toJsonValue(),
      },
    };
  }
}
