import 'dart:async';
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

  test('the native vanity calibration returns a usable device rate', () async {
    final rate = await measureVanitySearchRate();
    expect(rate, isNotNull);
    expect(rate!.isFinite, isTrue);
    expect(rate, greaterThan(0));
  });

  test('a running native vanity search can be stopped before saving', () async {
    final cancel = Completer<void>();
    final samples = <app.VanitySearchProgress>[];
    final operation = const RustMnemonicWalletAccountKeyCreator().create(
      wordlist: app.MnemonicWordlist.english,
      mode: app.MnemonicWalletAccountCreationMode.vanity(
        wordCount: app.MnemonicWordCount.words12,
        pattern: app.VanityAddressPattern(prefix: 'z' * 44),
      ),
      passphrase: app.MnemonicPassphrase.empty(),
      derivationPath: app.DerivationPath.parse('m/44/501/0/0'),
      vanitySearchCancellation: cancel.future,
      onVanitySearchProgress: (progress) {
        if (progress == null) return;
        samples.add(progress);
        if (samples.length >= 2 &&
            progress.attempts > 0 &&
            !cancel.isCompleted) {
          cancel.complete();
        }
      },
    );
    final result = expectLater(
      operation,
      throwsA(isA<app.VanitySearchCancelledException>()),
    );
    try {
      await result.timeout(const Duration(seconds: 10));
    } finally {
      if (!cancel.isCompleted) cancel.complete();
    }
    expect(samples.last.attempts, greaterThanOrEqualTo(samples.first.attempts));
    expect(samples.last.elapsed, greaterThan(samples.first.elapsed));
    final count = samples.length;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(samples, hasLength(count));
  }, testOn: 'mac-os');

  test(
    'derivation reports a missing or inaccessible mnemonic through the bridge',
    () async {
      await expectLater(
        const RustMnemonicWalletAccountKeyDeriver().derive(
          mnemonicId: app.MnemonicId(Uint8List(16)),
          passphrase: app.MnemonicPassphrase.empty(),
          existingAddress: app.AccountAddress(Uint8List(32)),
          existingPath: app.DerivationPath.parse('m/44/501/0/0'),
          newPath: app.DerivationPath.parse('m/44/501/1/0'),
        ),
        throwsA(isA<MnemonicWalletAccountKeyDeriverError>()),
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
