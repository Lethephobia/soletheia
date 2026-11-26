import 'dart:typed_data';

import 'package:application/application.dart' as app;
import 'package:infrastructure/infrastructure.dart';
import 'package:infrastructure/src/rust_bridge/application/keypair/derivation_path.dart';
import 'package:infrastructure/src/rust_bridge/application/mnemonic/mnemonic_entropy.dart';
import 'package:infrastructure/src/rust_bridge/application/vanity/vanity_address_pattern.dart';
import 'package:infrastructure/src/rust_bridge/application/vanity/vanity_address_pattern_error.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  test('the bridge validates inputs using the Rust value objects', () {
    expect(
      () => MnemonicEntropy(bytes: Uint8List(15)),
      throwsA(
        isA<MnemonicGeneratorError>().having(
          (error) => error.actualBytes,
          'actualBytes',
          BigInt.from(15),
        ),
      ),
    );
    expect(
      () => VanityAddressPattern(prefix: '0', suffix: ''),
      throwsA(VanityAddressPatternError.invalidCharacters),
    );
    expect(
      () => DerivationPath.parse(value: 'invalid'),
      throwsA(isA<KeypairDeriverError>()),
    );
  });

  test(
    'derivation reports a missing or inaccessible mnemonic through the bridge',
    () async {
      await expectLater(
        const RustMnemonicAccountKeyDeriver().derive(
          mnemonicId: app.MnemonicId(Uint8List(16)),
          passphrase: app.MnemonicPassphrase.empty(),
          existingAddress: app.AccountAddress(Uint8List(32)),
          existingPath: app.DerivationPath.parse('m/44/501/0/0'),
          newPath: app.DerivationPath.parse('m/44/501/1/0'),
        ),
        throwsA(isA<MnemonicAccountKeyDeriverError>()),
      );
    },
  );

  test(
    'both exporters propagate device storage errors through the bridge',
    () async {
      // Unsigned test processes can receive an entitlement error before lookup.
      await expectLater(
        const RustPrivateKeyExporter().export(
          app.AccountAddress(Uint8List(32)),
        ),
        throwsA(
          anyOf(
            isA<app.PrivateKeyExporterNotFoundException>(),
            isA<app.PrivateKeyExporterStorageException>(),
            isA<app.PrivateKeyExporterUnsupportedException>(),
          ),
        ),
      );
      await expectLater(
        const RustMnemonicExporter().export(app.MnemonicId(Uint8List(16))),
        throwsA(
          anyOf(
            isA<app.MnemonicExporterNotFoundException>(),
            isA<app.MnemonicExporterStorageException>(),
            isA<app.MnemonicExporterUnsupportedException>(),
          ),
        ),
      );
    },
  );
}
