import 'package:application/account.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const checker = RustAccountAddressCurveChecker();

  test('checks public keys and associated token addresses through Rust', () {
    final wallet = AccountAddress.fromBase58(
      'AKnL4NNf3DGWZJS6cPknBuEGnVsV4A4m5tgebLHaRSZ9',
    );
    final ata = AccountAddress.fromBase58(
      'aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs',
    );
    expect(checker.isOnCurve(wallet), isTrue);
    expect(checker.isOnCurve(ata), isFalse);
  });
}
