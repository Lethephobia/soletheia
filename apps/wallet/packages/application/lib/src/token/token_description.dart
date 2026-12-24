import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_description.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenDescription with _$TokenDescription {
  const factory TokenDescription(String value) = _TokenDescription;
}
