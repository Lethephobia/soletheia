import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final zero = Lamports(BigInt.zero);
  final funded = Lamports(BigInt.one);

  TransactionMeta meta(List<Lamports>? before, List<Lamports>? after) {
    return TransactionMeta(
      fee: zero,
      preBalances: before,
      postBalances: after,
      err: null,
      innerInstructions: null,
    );
  }

  test('only a transition from positive lamports to zero marks a closure', () {
    final value = meta(
      [funded, zero, zero, funded],
      [zero, zero, funded, funded],
    );
    expect(value.isAccountClosedAt(TransactionAccountIndex(0)), isTrue);
    for (final index in [1, 2, 3, 4]) {
      expect(value.isAccountClosedAt(TransactionAccountIndex(index)), isFalse);
    }
  });

  test('missing balances do not imply closure', () {
    final index = TransactionAccountIndex(0);
    expect(meta(null, [zero]).isAccountClosedAt(index), isFalse);
    expect(meta([funded], null).isAccountClosedAt(index), isFalse);
    expect(meta([funded], []).isAccountClosedAt(index), isFalse);
  });
}
