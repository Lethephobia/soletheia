import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('indents the document while preserving keys, literals and escapes', () {
    const source =
        r' { "n": [900719925474099312345,1.00e+88], "s": "a: { [ , \"q\" ] }", "a": {  }, "a": [ ] } ';
    const document = TokenMetadataJson(source);
    expect(document.format(), r'''{
  "n": [
    900719925474099312345,
    1.00e+88
  ],
  "s": "a: { [ , \"q\" ] }",
  "a": {},
  "a": []
}''');
    expect(document.value, source);
  });
}
