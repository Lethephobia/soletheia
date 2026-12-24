import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_trait_value.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenTraitValue with _$TokenTraitValue {
  const factory TokenTraitValue(String value) = _TokenTraitValue;
}
