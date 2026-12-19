import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const deriver = RustAssociatedTokenAccountAddressDeriver();
  final mint = MintAccountAddress(
    AccountAddress.fromBase58('So11111111111111111111111111111111111111112'),
  );

  // Reference vectors from solana find-program-derived-address.
  for (final (wallet, program, expected) in [
    (
      '11111111111111111111111111111111',
      TokenProgram.original,
      'aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs',
    ),
    (
      '11111111111111111111111111111111',
      TokenProgram.token2022,
      '2sZUUBGq1i6aE47ZoxCaCW89jmYm2EXLPPmNMgMDXHMS',
    ),
    (
      '11111111111111111111111111111112',
      TokenProgram.original,
      '5os4kc32895qa1smTDGsAVXRiisXRo4UJWauUePnas1u',
    ),
  ]) {
    test('derives the ${program.name} address for $wallet', () async {
      final result = await deriver.derive(
        wallet: AccountAddress.fromBase58(wallet),
        mint: mint,
        tokenProgram: program,
      );
      expect(result, TokenAccountAddress(AccountAddress.fromBase58(expected)));
    });
  }
}
