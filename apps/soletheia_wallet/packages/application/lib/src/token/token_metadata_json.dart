import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_metadata_json.freezed.dart';

/// The original text of a decoded token metadata document.
@Freezed(copyWith: false)
sealed class TokenMetadataJson with _$TokenMetadataJson {
  const TokenMetadataJson._();

  const factory TokenMetadataJson(String value) = _TokenMetadataJson;

  // Match strings as a whole so formatting changes only structural whitespace.
  static final _formatTokens = RegExp(
    r'"(?:[^"\\]|\\.)*"|\{\s*\}|\[\s*\]|[{}\[\],:]|\s+',
  );

  String format() {
    var depth = 0;
    String newLine() => '\n${'  ' * depth}';
    return value.replaceAllMapped(_formatTokens, (match) {
      final token = match[0]!;
      switch (token) {
        case '{' || '[':
          depth++;
          return '$token${newLine()}';
        case '}' || ']':
          depth--;
          return '${newLine()}$token';
        case ',':
          return ',${newLine()}';
        case ':':
          return ': ';
        default:
          if (token.startsWith('"')) return token;
          if (token.startsWith('{')) return '{}';
          if (token.startsWith('[')) return '[]';
          return '';
      }
    });
  }
}
