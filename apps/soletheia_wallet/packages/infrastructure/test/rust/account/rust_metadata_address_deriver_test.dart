import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const deriver = RustMetadataAddressDeriver();
  final address = AccountAddress.fromBase58(
    'So11111111111111111111111111111111111111112',
  );

  test('derives different Metaplex metadata and edition addresses', () async {
    final mint = MintAccountAddress(address);
    final metadata = await deriver.deriveMetaplexMetadata(mint);
    final edition = await deriver.deriveMetaplexMetadata(mint, edition: true);
    expect(metadata.toBase58(), '6dM4TqWyWJsbx7obrdLcviBkTafD5E8av61zfU6jq57X');
    expect(edition.toBase58(), '7r1W5yu5i7ev1wPNGsNuRLcdKW1sCy2x4rwyQkdi9ew2');
  });

  test('distinguishes a missing PMP authority from the zero address', () async {
    final canonical = await deriver.derivePmpRecord(address, PmpSeed.security);
    final published = await deriver.derivePmpRecord(
      address,
      PmpSeed.security,
      authority: AccountAddress(Uint8List(32)),
    );
    expect(
      canonical.toBase58(),
      '8K3Pg9RicMEbPZmDBxMutp1dAD8qMWxA1JPJHPvnrfoj',
    );
    expect(
      published.toBase58(),
      'D6im6A6GpdYtt4rgVGjnh6hHnvyJ7tyWndDBDu3RFVBs',
    );
  });

  test('rejects a seeded address owner ending in the PDA marker', () async {
    final owner = AccountAddress(
      Uint8List(32)..setAll(11, 'ProgramDerivedAddress'.codeUnits),
    );
    await expectLater(
      deriver.deriveAnchorIdl(owner),
      throwsA(isA<InvalidAnchorIdlOwner>()),
    );
  });
}
