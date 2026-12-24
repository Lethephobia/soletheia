import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const TransactionDraftResolver resolver = DefaultTransactionDraftResolver();
  final payer = AccountAddress(Uint8List(32)..last = 1);
  final other = AccountAddress(Uint8List(32)..last = 2);
  final destination = AccountAddress(Uint8List(32)..last = 3);
  final mint = MintAccountAddress(AccountAddress(Uint8List(32)..last = 4));

  Lamports lamports(int value) => Lamports(BigInt.from(value));

  InstructionDraft transfer(
    AccountAddress source,
    AccountAddress destination,
    int amount,
  ) {
    return InstructionDraft.transferSol(
      source: source,
      destination: destination,
      amount: TransferSolAmount.fixed(lamports(amount)),
    );
  }

  InstructionDraft max(AccountAddress source, AccountAddress destination) {
    return InstructionDraft.transferSol(
      source: source,
      destination: destination,
      amount: const TransferSolAmount.max(),
    );
  }

  final create = InstructionDraft.createIdempotent(
    funder: payer,
    wallet: other,
    tokenProgram: TokenProgram.original,
    mint: mint,
  );

  TransactionDraft draft(List<InstructionDraft> instructions) {
    return TransactionDraft(feePayer: payer, instructions: instructions);
  }

  final token = TokenAccountAddress(AccountAddress(Uint8List(32)..last = 5));
  final close = CloseAccountInstructionDraft(
    tokenProgram: TokenProgram.original,
    account: token,
    destination: payer,
    owner: other,
  );

  test(
    'a Core transfer preserves Max SOL and instruction order without ATA costs',
    () {
      final core = InstructionDraft.mplCoreTransferV1(
        asset: NftAssetId(mint.value),
        payer: payer,
        authority: payer,
        newOwner: other,
      );
      final send = max(payer, destination);
      for (final instructions in [
        [core, send],
        [send, core],
      ]) {
        final resolved = resolver.resolve(
          draft(instructions),
          balances: {payer: lamports(100)},
          fee: lamports(5),
        );
        expect(resolved.instructions, [
          for (final item in instructions)
            if (item == core) core else transfer(payer, destination, 95),
        ]);
      }
    },
  );

  test('credits only the close destination and only after execution', () {
    final send = max(payer, destination);
    final burn = InstructionDraft.burnChecked(
      tokenProgram: close.tokenProgram,
      account: token,
      mint: mint,
      authority: other,
      amount: TokenAmount(BigInt.from(1000000)),
      decimals: TokenDecimals(6),
    );
    for (final (instructions, expected) in [
      ([burn, close, send], 115),
      ([burn, send, close], 95),
      ([close, send], 115),
      ([send, close], 95),
      ([close.copyWith(destination: other), send], 95),
      ([close, send, transfer(payer, other, 10)], 105),
      ([transfer(payer, token.value, 10), close, send], 115),
    ]) {
      final result = resolver.resolve(
        draft(instructions),
        balances: {payer: lamports(100), token.value: lamports(20)},
        fee: lamports(5),
      );
      expect(
        result.instructions[instructions.indexOf(send)],
        transfer(payer, destination, expected),
      );
    }
  });

  test(
    'uses the lamports at close time and does not convert SPL amounts to SOL',
    () {
      final wrapped = MintAccountAddress(
        AccountAddress.fromBase58(
          'So11111111111111111111111111111111111111112',
        ),
      );
      final checked = TransferCheckedInstructionDraft(
        tokenProgram: TokenProgram.original,
        source: token,
        mint: wrapped,
        destination: TokenAccountAddress(other),
        authority: payer,
        amount: TokenAmount(BigInt.from(7)),
        decimals: TokenDecimals(9),
      );
      for (final (item, value) in [
        (checked, 108),
        (checked.copyWith(mint: mint), 115),
        (
          checked.copyWith(source: checked.destination, destination: token),
          122,
        ),
      ]) {
        final result = resolver.resolve(
          draft([item, close, max(payer, destination)]),
          balances: {payer: lamports(100), token.value: lamports(20)},
          fee: lamports(5),
        );
        expect(result.instructions.last, transfer(payer, destination, value));
      }
    },
  );

  test('combines multiple refunds without using an unknown balance', () {
    final another = close.copyWith(account: TokenAccountAddress(other));
    final input = draft([close, another, max(payer, destination)]);
    final balances = {payer: lamports(5), token.value: lamports(20)};
    expect(
      () => resolver.resolve(input, balances: balances, fee: lamports(5)),
      throwsA(isA<MissingMaxTransferBalance>()),
    );
    balances[other] = lamports(10);
    final result = resolver.resolve(
      input,
      balances: balances,
      fee: lamports(5),
    );
    expect(result.instructions.last, transfer(payer, destination, 30));
  });

  test('preserves memos around a Max transfer without reserving lamports', () {
    const first = InstructionDraft.memo(memo: TransactionMemo('first'));
    const last = InstructionDraft.memo(memo: TransactionMemo('last'));
    final result = resolver.resolve(
      draft([first, max(payer, destination), last]),
      balances: {payer: lamports(100)},
      fee: lamports(5),
    );
    expect(result, draft([first, transfer(payer, destination, 95), last]));
  });

  test('passes through drafts without Max even without a balance snapshot', () {
    final original = draft([create, transfer(payer, destination, 10)]);
    expect(
      resolver.resolve(original, balances: {}, fee: lamports(5)),
      same(original),
    );
  });

  test('deducts the total fee once and preserves fixed transfers on both sides of Max', () {
    final first = transfer(payer, other, 10);
    final last = transfer(payer, other, 20);
    final original = draft([first, max(payer, destination), last]);
    final result = resolver.resolve(
      original,
      balances: {payer: lamports(100)},
      fee: lamports(5),
    );
    expect(result, draft([first, transfer(payer, destination, 65), last]));
    expect(original.instructions[1], max(payer, destination));
    expect(
      resolver
          .resolve(original, balances: {payer: lamports(80)}, fee: lamports(7))
          .instructions[1],
      transfer(payer, destination, 43),
    );
  });

  test(
    'uses earlier credits and charges only the fee payer across Max sources',
    () {
      final result = resolver.resolve(
        draft([max(payer, other), max(other, destination)]),
        balances: {payer: lamports(100), other: lamports(20)},
        fee: lamports(5),
      );
      expect(
        result,
        draft([transfer(payer, other, 95), transfer(other, destination, 115)]),
      );
    },
  );

  test(
    'reserves later payments only to the extent required in execution order',
    () {
      final credit = transfer(other, payer, 15);
      final debit = transfer(payer, destination, 20);
      final sendMax = max(payer, destination);
      for (final (instructions, expected) in [
        ([sendMax, credit, debit], 90),
        ([sendMax, debit, credit], 75),
        ([credit, sendMax, debit], 90),
        ([sendMax, credit], 95),
      ]) {
        final result = resolver.resolve(
          draft(instructions),
          balances: {payer: lamports(100)},
          fee: lamports(5),
        );
        expect(
          result.instructions[instructions.indexOf(sendMax)],
          transfer(payer, destination, expected),
        );
      }
    },
  );

  test(
    'accounts for creation costs by instruction, including an explicit no-op',
    () {
      final original = draft([create, max(payer, destination), create]);
      for (final (before, after) in [(20, 0), (0, 20)]) {
        final result = resolver.resolve(
          original,
          balances: {payer: lamports(100)},
          fee: lamports(5),
          accountCreationCosts: {
            InstructionIndex(0): lamports(before),
            InstructionIndex(2): lamports(after),
          },
        );
        expect(
          result,
          draft([create, transfer(payer, destination, 75), create]),
        );
      }
    },
  );

  test('requires a known cost only for creation funded by a Max source', () {
    final original = draft([max(payer, destination), create]);
    expect(
      () => resolver.resolve(
        original,
        balances: {payer: lamports(100)},
        fee: lamports(5),
      ),
      throwsA(
        isA<MissingAccountCreationCost>().having(
          (error) => error.index,
          'index',
          InstructionIndex(1),
        ),
      ),
    );
    final result = resolver.resolve(
      draft([create, max(other, destination)]),
      balances: {other: lamports(100)},
      fee: lamports(5),
    );
    expect(result, draft([create, transfer(other, destination, 100)]));
  });

  test('does not treat SPL token amounts as lamports', () {
    final checked = InstructionDraft.transferChecked(
      tokenProgram: TokenProgram.token2022,
      source: TokenAccountAddress(other),
      mint: mint,
      destination: TokenAccountAddress(destination),
      authority: payer,
      amount: TokenAmount(BigInt.from(2000)),
      decimals: TokenDecimals(6),
    );
    final result = resolver.resolve(
      draft([max(payer, destination), checked]),
      balances: {payer: lamports(100)},
      fee: lamports(5),
    );
    expect(result, draft([transfer(payer, destination, 95), checked]));
  });

  test('keeps exact amounts above the safe integer range for doubles', () {
    final balance = (BigInt.one << 64) - BigInt.one;
    final result = resolver.resolve(
      draft([max(payer, destination)]),
      balances: {payer: Lamports(balance)},
      fee: lamports(2),
    );
    final resolved = result.instructions.single as TransferSolInstructionDraft;
    expect(
      resolved.amount,
      TransferSolAmount.fixed(Lamports(balance - BigInt.two)),
    );
  });

  test('rejects duplicate Max, self-transfers and absent balances', () {
    final sendMax = max(payer, destination);
    TransactionDraft resolve(List<InstructionDraft> instructions) {
      return resolver.resolve(
        draft(instructions),
        balances: {payer: lamports(100)},
        fee: lamports(5),
      );
    }

    expect(
      () => resolve([sendMax, max(payer, other)]),
      throwsA(isA<DuplicateMaxTransfer>()),
    );
    expect(
      () => resolve([max(payer, payer)]),
      throwsA(isA<MaxTransferToSelf>()),
    );
    expect(
      () => resolve([max(other, destination)]),
      throwsA(isA<MissingMaxTransferBalance>()),
    );
  });

  test('rejects a zero remainder and cannot borrow from a later credit', () {
    final sendMax = max(payer, destination);
    for (final instructions in [
      [sendMax, transfer(payer, destination, 95)],
      [transfer(payer, destination, 95), sendMax],
      [transfer(payer, destination, 96), transfer(other, payer, 5), sendMax],
      [sendMax, transfer(other, payer, 5), transfer(payer, destination, 101)],
    ]) {
      expect(
        () => resolver.resolve(
          draft(instructions),
          balances: {payer: lamports(100)},
          fee: lamports(5),
        ),
        throwsA(isA<InsufficientMaxTransferBalance>()),
      );
    }
  });
}
