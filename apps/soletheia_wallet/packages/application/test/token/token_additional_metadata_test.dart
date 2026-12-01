import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('retains the original keys and values as an immutable snapshot', () {
    final fields = {' Website ': '  arbitrary value  ', 'website': ''};
    final metadata = TokenAdditionalMetadata(fields);
    final same = TokenAdditionalMetadata(Map.of(fields));
    fields.clear();

    expect(metadata.value, {' Website ': '  arbitrary value  ', 'website': ''});
    expect(metadata, same);
    expect(metadata.hashCode, same.hashCode);
    expect(metadata.value.clear, throwsUnsupportedError);
    expect(TokenAdditionalMetadata({}), const TokenAdditionalMetadata.empty());
  });
}
