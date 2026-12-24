import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_external_uri.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenExternalUri with _$TokenExternalUri {
  const factory TokenExternalUri(Uri value) = _TokenExternalUri;

  static TokenExternalUri? tryParse(String text, {Uri? base}) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null) return null;
    final resolved = base?.resolveUri(uri) ?? uri;
    if (resolved.host.isEmpty ||
        !const {'https', 'http', 'ipfs', 'ar'}.contains(resolved.scheme)) {
      return null;
    }
    return TokenExternalUri(resolved);
  }
}
