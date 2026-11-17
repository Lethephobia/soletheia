import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_trait_type.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenTraitType with _$TokenTraitType {
  const factory TokenTraitType(String value) = _TokenTraitType;
}
