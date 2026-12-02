import 'dart:convert';
import 'dart:typed_data';

/// Applies the same limit while inflating on-chain data and receiving HTTP data.
class PmpDocumentBytes extends ByteConversionSink {
  static const limit = 1024 * 1024;
  final _bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> chunk) {
    if (_bytes.length + chunk.length > limit) {
      throw const FormatException('Oversized PMP document');
    }
    _bytes.add(chunk);
  }

  @override
  void close() {}

  String decode() => utf8.decode(_bytes.takeBytes());
}
