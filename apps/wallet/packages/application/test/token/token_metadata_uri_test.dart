import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts absolute off-chain references with different schemes', () {
    for (final text in [
      'https://example.com/token.json',
      'ipfs://cid/token.json',
    ]) {
      expect(TokenMetadataUri.tryParse(text)?.value, Uri.parse(text));
    }
  });

  test('omits empty, relative and malformed references', () {
    for (final text in ['', 'metadata.json', 'https://[broken']) {
      expect(TokenMetadataUri.tryParse(text), isNull, reason: text);
    }
  });
}
