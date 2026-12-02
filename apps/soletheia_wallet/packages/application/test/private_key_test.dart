import 'package:application/wallet_account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the Base58 value explicitly and redacts log output', () {
    const key = PrivateKey('encoded');
    expect(key.base58, 'encoded');
    expect(key, const PrivateKey('encoded'));
    expect(key.toString(), 'PrivateKey(<redacted>)');
  });
}
