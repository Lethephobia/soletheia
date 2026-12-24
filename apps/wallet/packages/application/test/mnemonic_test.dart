import 'package:application/mnemonic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps an immutable snapshot of the exported words', () {
    final words = ['first', 'second'];
    final mnemonic = Mnemonic(words);
    words.clear();
    expect(mnemonic, Mnemonic(['first', 'second']));
    expect(() => mnemonic.words.clear(), throwsUnsupportedError);
    expect(mnemonic.toString(), 'Mnemonic(<redacted>)');
  });
}
