import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_image_uri.freezed.dart';

@freezed
sealed class TokenImageUri with _$TokenImageUri {
  const factory TokenImageUri(Uri value) = _TokenImageUri;
}
