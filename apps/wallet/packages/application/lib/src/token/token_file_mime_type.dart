import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_file_mime_type.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenFileMimeType with _$TokenFileMimeType {
  const factory TokenFileMimeType(String value) = _TokenFileMimeType;
}
