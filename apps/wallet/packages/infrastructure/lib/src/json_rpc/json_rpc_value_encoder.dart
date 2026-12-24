import 'dart:convert';

/// Encodes exact integer values in JSON-RPC payloads.
abstract final class JsonRpcValueEncoder {
  static String encode(Object? value) {
    return switch (value) {
      final BigInt number => number.toString(),
      final List<Object?> items => '[${items.map(encode).join(',')}]',
      final Map<String, Object?> fields =>
        '{${fields.entries.map((entry) => '${jsonEncode(entry.key)}:${encode(entry.value)}').join(',')}}',
      _ => jsonEncode(value),
    };
  }
}
