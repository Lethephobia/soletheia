import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AccountAddress address(int n) => AccountAddress(Uint8List(32)..last = n);
  final wallet = address(1);
  final other = address(2);
  final usd = MintAccountAddress(address(3));
  final eur = MintAccountAddress(address(4));
  TransactionTokenBalance balance(
    int index,
    AccountAddress? owner,
    MintAccountAddress mint,
    int amount,
  ) {
    return TransactionTokenBalance(
      accountIndex: TransactionAccountIndex(index),
      owner: owner,
      mint: mint,
      decimals: TokenDecimals(2),
      amount: TokenAmount(BigInt.from(amount)),
    );
  }

  TransactionMeta meta(
    List<TransactionTokenBalance>? before,
    List<TransactionTokenBalance>? after, {
    bool failed = false,
  }) {
    return TransactionMeta(
      fee: Lamports(BigInt.one),
      err: failed
          ? const TransactionExecutionError.transaction('failure')
          : null,
      innerInstructions: null,
      preTokenBalances: before,
      postTokenBalances: after,
    );
  }

  test('keeps both sides of a transfer by index regardless of owner or snapshot order', () {
    final changes = meta(
      [
        balance(0, wallet, usd, 25000),
        balance(1, other, usd, 2000),
        balance(2, wallet, usd, 100),
      ],
      [
        balance(2, other, usd, 100),
        balance(1, null, usd, 12000),
        balance(0, wallet, usd, 15000),
      ],
    ).tokenBalanceChanges;
    final debit = changes[TransactionAccountIndex(0)]!.single;
    expect(debit.before.value, BigInt.from(25000));
    expect(debit.after.value, BigInt.from(15000));
    expect(debit.toDecimalString(), '-100');
    expect(
      changes[TransactionAccountIndex(1)]!.single.toDecimalString(),
      '100',
    );
    expect(changes, hasLength(2));
  });

  test(
    'treats a newly opened or closed account as zero on its absent side',
    () {
      final changes = meta(
        [balance(1, wallet, usd, 123)],
        [balance(2, wallet, usd, 123)],
      ).tokenBalanceChanges;
      expect(
        changes[TransactionAccountIndex(1)]!.single.after.value,
        BigInt.zero,
      );
      expect(
        changes[TransactionAccountIndex(2)]!.single.before.value,
        BigInt.zero,
      );
    },
  );

  test(
    'preserves separate amounts if an index is reinitialized with another mint',
    () {
      final changes = meta(
        [balance(1, wallet, usd, 100)],
        [balance(1, wallet, eur, 100)],
      ).tokenBalanceChanges;
      expect(
        {
          for (final change in changes.values.single)
            change.mint: change.toDecimalString(),
        },
        {usd: '-1', eur: '1'},
      );
    },
  );

  test('missing recording and failed transactions do not report movements', () {
    final snapshot = [balance(1, wallet, usd, 50)];
    for (final value in [
      meta(null, snapshot),
      meta(snapshot, null),
      meta([], snapshot, failed: true),
    ]) {
      expect(value.tokenBalanceChanges, isEmpty);
    }
  });
}
