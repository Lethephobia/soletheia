import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_media_category.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenMediaCategory with _$TokenMediaCategory {
  const factory TokenMediaCategory(String value) = _TokenMediaCategory;
}
