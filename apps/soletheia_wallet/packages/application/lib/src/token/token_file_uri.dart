import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_file_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenFileUri with _$TokenFileUri {
  const factory TokenFileUri(Uri value) = _TokenFileUri;
}
