import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_name.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenName with _$TokenName {
  const factory TokenName(String value) = _TokenName;
}
