import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_external_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenExternalUri with _$TokenExternalUri {
  const factory TokenExternalUri(Uri value) = _TokenExternalUri;
}
