import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AccountAddress address(int value) {
    return AccountAddress(Uint8List(32)..last = value);
  }

  final feePayer = address(1);
  final solSource = address(2);
  final solDestination = address(3);
  final solTransfer = InstructionDraft.transferSol(
    source: solSource,
    destination: solDestination,
    amount: TransferSolAmount.fixed(Lamports(BigInt.from(123))),
  );

  test('starts with automatic limits and retains settings when instructions change', () {
    final draft = TransactionDraft(feePayer: feePayer);
    expect(draft.config.computeUnitLimit, const ComputeUnitLimit.auto());
    expect(
      draft.config.loadedAccountsDataSizeLimit,
      const LoadedAccountsDataSizeLimit.auto(),
    );
    expect(draft.config.heapSize, isNull);
    expect(draft.config.priorityFee, isNull);
    final config = draft.config.copyWith(
      computeUnitLimit: ComputeUnitLimit.fixed(
        ComputeUnits(BigInt.from(100000)),
      ),
      priorityFee: Lamports(BigInt.from(50)),
    );
    final configured = draft.copyWith(config: config);
    expect(configured, isNot(draft));
    final edited = configured.copyWith(instructions: [solTransfer]);
    expect(edited.config, config);
    expect(draft.config, const TransactionConfigDraft());
  });

  test(
    'can start empty and edit the ordered list without mutating a draft',
    () {
      final empty = TransactionDraft(feePayer: feePayer);
      expect(empty.instructions, isEmpty);

      final input = [solTransfer, solTransfer];
      final draft = TransactionDraft(feePayer: feePayer, instructions: input);
      input.clear();
      expect(draft.instructions, [solTransfer, solTransfer]);
      expect(draft.instructions.clear, throwsUnsupportedError);

      final edited = draft.copyWith(instructions: input);
      input.add(solTransfer);
      expect(edited, empty);
      expect(draft.instructions, [solTransfer, solTransfer]);
    },
  );

  for (final program in TokenProgram.values) {
    test(
      'preserves ATA creation before a checked transfer for ${program.name}',
      () {
        final mint = MintAccountAddress(address(4));
        final source = TokenAccountAddress(address(5));
        final destination = TokenAccountAddress(address(6));
        final create = InstructionDraft.createIdempotent(
          funder: feePayer,
          wallet: solDestination,
          tokenProgram: program,
          mint: mint,
        );
        final transfer = InstructionDraft.transferChecked(
          tokenProgram: program,
          source: source,
          mint: mint,
          destination: destination,
          authority: solSource,
          amount: TokenAmount(BigInt.from(1250000)),
          decimals: TokenDecimals(6),
        );
        final draft = TransactionDraft(
          feePayer: feePayer,
          instructions: [create, transfer, solTransfer],
        );
        expect(draft.feePayer, feePayer);
        expect(draft.instructions, [create, transfer, solTransfer]);
        final checked =
            draft.instructions[1] as TransferCheckedInstructionDraft;
        expect(checked.tokenProgram, program);
        expect(checked.authority, solSource);
        expect(checked.amount.toDecimalString(checked.decimals), '1.25');

        final revised = checked.copyWith(amount: TokenAmount(BigInt.one));
        final reordered = draft.copyWith(
          instructions: [solTransfer, create, revised],
        );
        expect(reordered.instructions, [solTransfer, create, revised]);
        expect(draft.instructions, [create, transfer, solTransfer]);
      },
    );
  }
}
