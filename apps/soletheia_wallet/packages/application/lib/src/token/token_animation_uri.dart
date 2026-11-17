import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_animation_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenAnimationUri with _$TokenAnimationUri {
  const factory TokenAnimationUri(Uri value) = _TokenAnimationUri;
}
