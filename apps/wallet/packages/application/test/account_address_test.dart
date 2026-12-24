import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts only Base58 strings encoding exactly 32 bytes', () {
    final address = AccountAddress(Uint8List(32)..last = 1);
    expect(AccountAddress.tryParse(address.toBase58()), address);
    for (final value in [
      '',
      '1' * 31,
      '1' * 33,
      '0' * 32,
      'z' * 44,
      '1' * 45,
    ]) {
      expect(AccountAddress.tryParse(value), isNull);
    }
  });

  test('round-trips a Base58 address with leading zero bytes', () {
    final bytes = Uint8List(32)..last = 1;
    const encoded = '11111111111111111111111111111112';
    expect(AccountAddress(bytes).toBase58(), encoded);
    expect(AccountAddress.fromBase58(encoded), AccountAddress(bytes));
    expect(
      () => AccountAddress.fromBase58('1'),
      throwsA(isA<InvalidAccountAddressLengthException>()),
    );
  });

  test('rejects addresses shorter or longer than 32 bytes', () {
    for (final size in [0, 31, 33]) {
      expect(
        () => AccountAddress(Uint8List(size)),
        throwsA(
          isA<InvalidAccountAddressLengthException>().having(
            (error) => error.actualBytes,
            'actualBytes',
            size,
          ),
        ),
      );
    }
  });

  test('keeps a stable map key based on the address bytes', () {
    final input = Uint8List(32)..[0] = 7;
    final address = AccountAddress(input);
    final accounts = {address: 'account'};
    final same = AccountAddress(Uint8List.fromList(input));

    input[0] = 9;
    expect(address.bytes[0], 7);
    expect(() => address.bytes[0] = 9, throwsUnsupportedError);
    expect(accounts[same], 'account');
    expect(accounts.containsKey(AccountAddress(input)), isFalse);
  });
}
