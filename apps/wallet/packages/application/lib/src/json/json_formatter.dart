abstract final class JsonFormatter {
  // Match strings as a whole so formatting changes only structural whitespace.
  static final _formatTokens = RegExp(
    r'"(?:[^"\\]|\\.)*"|\{\s*\}|\[\s*\]|[{}\[\],:]|\s+',
  );

  static String format(String value) {
    var depth = 0;
    String newLine() => '\n${'  ' * depth.clamp(0, 32)}';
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
