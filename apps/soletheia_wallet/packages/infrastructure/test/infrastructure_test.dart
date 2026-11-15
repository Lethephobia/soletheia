import 'dart:typed_data';

import 'package:application/application.dart' as app;
import 'package:infrastructure/infrastructure.dart';
import 'package:infrastructure/src/rust_bridge/application/keypair/derivation_path.dart';
import 'package:infrastructure/src/rust_bridge/application/mnemonic/mnemonic_entropy.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  test('the bridge validates inputs using the Rust value objects', () {
    expect(
      () => MnemonicEntropy(bytes: Uint8List(15)),
      throwsA(isA<MnemonicGeneratorError>()),
    );
    expect(
      () => DerivationPath.parse(value: 'invalid'),
      throwsA(isA<KeypairDeriverError>()),
    );
  });

  test(
    'both exporters propagate device storage errors through the bridge',
    () async {
      // Unsigned test processes can receive an entitlement error before lookup.
      final failure = throwsA(
        anyOf(
          isA<app.SecretExportNotFoundException>(),
          isA<app.SecretExportStorageException>(),
          isA<app.SecretExportUnsupportedException>(),
        ),
      );
      await expectLater(
        const RustPrivateKeyExporter().export(
          app.AccountAddress(Uint8List(32)),
        ),
        failure,
      );
      await expectLater(
        const RustMnemonicExporter().export(app.MnemonicId(Uint8List(16))),
        failure,
      );
    },
  );
}
