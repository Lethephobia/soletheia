import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/infrastructure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  test('sends the CLI keypair and address filename to the picker', () async {
    // Public Ed25519 test vector from RFC 8032, section 7.1.
    const hex =
        '9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60'
        'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a';
    final bytes = Uint8List.fromList([
      for (var i = 0; i < hex.length; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ]);
    final key = PrivateKey(base58.encode(bytes));
    final address = AccountAddress(bytes.sublist(32));
    const channel = BasicMessageChannel<Object?>(
      'dev.flutter.pigeon.infrastructure.KeypairFileApi.save',
      StandardMessageCodec(),
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var calls = 0;
    messenger.setMockDecodedMessageHandler(channel, (message) async {
      calls++;
      final args = message as List<Object?>;
      expect(args.first, '${address.toBase58()}.json');
      expect(jsonDecode(utf8.decode(args.last! as Uint8List)), bytes);
      return [false];
    });
    addTearDown(() => messenger.setMockDecodedMessageHandler(channel, null));

    final saver = PigeonKeypairFileSaver();
    expect(await saver.save(address, key), isFalse);
    await expectLater(
      saver.save(AccountAddress(Uint8List(32)), key),
      throwsA(isA<KeypairFileSaverException>()),
    );
    expect(calls, 1);
  });
}
