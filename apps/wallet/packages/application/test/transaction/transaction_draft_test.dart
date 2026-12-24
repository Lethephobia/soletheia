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
      'tracks spendable amounts in instruction order for ${program.name}',
      () {
        final token = TokenAccount(
          address: TokenAccountAddress(address(4)),
          program: program,
          mint: MintAccountAddress(address(5)),
          owner: feePayer,
          amount: TokenAmount(BigInt.from(100)),
          lamports: Lamports(BigInt.zero),
          data: AccountData(Uint8List(0)),
          delegatedAmount: TokenAmount(BigInt.zero),
          isAssociated: true,
        );
        final other = TokenAccountAddress(address(6));
        final incoming = InstructionDraft.transferChecked(
          tokenProgram: program,
          mint: token.mint,
          source: other,
          destination: token.address,
          authority: feePayer,
          amount: TokenAmount(BigInt.from(50)),
          decimals: TokenDecimals(2),
        );
        final outgoing = InstructionDraft.transferChecked(
          tokenProgram: program,
          mint: token.mint,
          source: token.address,
          destination: other,
          authority: feePayer,
          amount: TokenAmount(BigInt.from(10)),
          decimals: TokenDecimals(2),
        );
        final burn = InstructionDraft.burnChecked(
          tokenProgram: program,
          mint: token.mint,
          account: token.address,
          authority: feePayer,
          amount: TokenAmount(BigInt.from(120)),
          decimals: TokenDecimals(2),
        );
        final close = InstructionDraft.closeAccount(
          tokenProgram: program,
          account: token.address,
          destination: feePayer,
          owner: feePayer,
        );
        TokenAmount? remaining(List<InstructionDraft> instructions) =>
            TransactionDraft(
              feePayer: feePayer,
              instructions: instructions,
            ).remainingTokenAmount(token);
        expect(
          remaining([incoming, outgoing, burn]),
          TokenAmount(BigInt.from(20)),
        );
        expect(remaining([burn, incoming]), isNull);
        expect(remaining([close]), isNull);
      },
    );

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
