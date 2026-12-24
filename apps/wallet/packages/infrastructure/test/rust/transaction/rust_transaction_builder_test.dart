import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const TransactionBuilder builder = RustTransactionBuilder();
  final resolver = DefaultTransactionConfigResolver();
  final payer = AccountAddress(Uint8List(32)..last = 1);
  final solDestination = AccountAddress(Uint8List(32)..last = 2);
  final mint = MintAccountAddress(AccountAddress(Uint8List(32)..last = 3));
  final source = TokenAccountAddress(AccountAddress(Uint8List(32)..last = 4));
  final destination = TokenAccountAddress(
    AccountAddress(Uint8List(32)..last = 5),
  );
  final blockhash = Blockhash(Uint8List(32)..first = 9);
  final maxAmount = (BigInt.one << 64) - BigInt.one;

  InstructionDraft transfer(BigInt amount) {
    return InstructionDraft.transferSol(
      source: payer,
      destination: solDestination,
      amount: TransferSolAmount.fixed(Lamports(amount)),
    );
  }

  InstructionDraft checked(TokenProgram program, BigInt amount) {
    return InstructionDraft.transferChecked(
      tokenProgram: program,
      source: source,
      mint: mint,
      destination: destination,
      authority: payer,
      amount: TokenAmount(amount),
      decimals: TokenDecimals(6),
    );
  }

  Future<BuiltTransaction> build(
    List<InstructionDraft> instructions, {
    TransactionConfig? config,
  }) {
    final draft = TransactionDraft(feePayer: payer, instructions: instructions);
    return builder.build(
      draft: draft,
      recentBlockhash: blockhash,
      config: config ?? resolver.forSimulation(draft.config),
    );
  }

  test(
    'bridges Core TransferV1 accounts and optional collection in IDL order',
    () async {
      final asset = NftAssetId(source.value);
      final authority = destination.value;
      final program = NftStandard.coreProgram;
      for (final collection in [null, mint.value]) {
        final built = await build([
          InstructionDraft.mplCoreTransferV1(
            asset: asset,
            collection: collection,
            payer: payer,
            authority: authority,
            newOwner: solDestination,
          ),
        ]);
        final keys = built.accountKeys;
        expect(
          built.accounts
              .where((account) => account.signer)
              .map((a) => a.pubkey),
          unorderedEquals([payer, authority]),
        );
        expect(
          built.accounts
              .where((account) => account.writable)
              .map((a) => a.pubkey),
          unorderedEquals([payer, asset.value]),
        );
        expect(
          keys,
          unorderedEquals([
            payer,
            authority,
            asset.value,
            ?collection,
            solDestination,
            program,
            SystemAccount.programId,
          ]),
        );
        final bytes = built.transaction.bytes;
        expect(bytes[40], 1);
        final headers = 42 + 32 * keys.length + 8;
        expect(bytes.sublist(headers, bytes.length - 2 * 64), [
          keys.indexOf(program),
          7,
          2,
          0,
          keys.indexOf(asset.value),
          keys.indexOf(collection ?? program),
          keys.indexOf(payer),
          keys.indexOf(authority),
          keys.indexOf(solDestination),
          keys.indexOf(SystemAccount.programId),
          keys.indexOf(program),
          14,
          0,
        ]);
      }
    },
  );

  test('builds a UTF-8 memo after a transfer without another signer', () async {
    const text = '  支払い 🧾\n#123  ';
    final built = await build([
      transfer(BigInt.one),
      const InstructionDraft.memo(memo: TransactionMemo(text)),
    ]);
    final program = AccountAddress.fromBase58(
      'MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr',
    );
    final memo = built.accounts.singleWhere((a) => a.pubkey == program);
    expect(memo.writable, isFalse);
    expect(memo.signer, isFalse);
    expect(built.accounts.where((a) => a.signer).single.pubkey, payer);
    final bytes = built.transaction.bytes;
    final encoded = utf8.encode(text);
    expect(bytes.sublist(bytes.length - 64 - encoded.length), [
      ...encoded,
      ...Uint8List(64),
    ]);
  });

  test('rejects an unresolved Max before calling Rust', () async {
    final instruction = InstructionDraft.transferSol(
      source: payer,
      destination: solDestination,
      amount: const TransferSolAmount.max(),
    );
    await expectLater(
      build([instruction]),
      throwsA(isA<UnresolvedTransferSolAmount>()),
    );
  });

  test('builds the same message for resolved Max and fixed amounts', () async {
    final draft = TransactionDraft(
      feePayer: payer,
      instructions: [
        InstructionDraft.transferSol(
          source: payer,
          destination: solDestination,
          amount: const TransferSolAmount.max(),
        ),
      ],
    );
    final resolved = const DefaultTransactionDraftResolver().resolve(
      draft,
      balances: {payer: Lamports(BigInt.from(10000))},
      fee: Lamports(BigInt.from(5000)),
    );
    final actual = await build(resolved.instructions);
    final expected = await build([transfer(BigInt.from(5000))]);
    expect(actual, expected);
  });

  test('encodes a v1 SOL transfer with all four config fields', () async {
    final built = await build(
      [transfer(maxAmount)],
      config: TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.from(65536)),
        loadedAccountsDataSizeLimit: TransactionByteSize(128 * 1024),
        heapSize: TransactionByteSize(64 * 1024),
        priorityFee: Lamports(BigInt.from(500)),
      ),
    );
    final bytes = built.transaction.bytes;
    final data = ByteData.sublistView(bytes);
    // Version, header, config mask, blockhash, instruction and address counts.
    expect(bytes.sublist(0, 8), [0x81, 1, 0, 1, 31, 0, 0, 0]);
    expect(bytes.sublist(8, 40), blockhash.bytes);
    expect(bytes.sublist(40, 42), [1, 3]);
    expect(bytes.sublist(42, 138), [
      ...payer.bytes,
      ...solDestination.bytes,
      ...Uint8List(32), // System Program.
    ]);
    const configOffset = 42 + 3 * 32;
    expect(data.getUint64(configOffset, Endian.little), 500);
    expect(data.getUint32(configOffset + 8, Endian.little), 65536);
    expect(data.getUint32(configOffset + 12, Endian.little), 128 * 1024);
    expect(data.getUint32(configOffset + 16, Endian.little), 64 * 1024);
    const instructionOffset = configOffset + 20;
    // Program index, account count, data length, source and destination indices.
    expect(bytes.sublist(instructionOffset, instructionOffset + 6), [
      2,
      2,
      12,
      0,
      0,
      1,
    ]);
    expect(data.getUint32(instructionOffset + 6, Endian.little), 2);
    expect(bytes.sublist(instructionOffset + 10), [
      ...List.filled(8, 255),
      ...Uint8List(64), // Empty signature.
    ]);
  });

  for (final program in TokenProgram.values) {
    test('burns base units before closing for $program in IDL order', () async {
      final burn = BurnCheckedInstructionDraft(
        tokenProgram: program,
        account: source,
        mint: mint,
        authority: payer,
        amount: TokenAmount(maxAmount),
        decimals: TokenDecimals(6),
      );
      final built = await build([
        burn,
        InstructionDraft.closeAccount(
          tokenProgram: program,
          account: source,
          destination: solDestination,
          owner: payer,
        ),
      ]);
      final keys = built.accountKeys;
      expect(built.accounts.where((a) => a.signer).single.pubkey, payer);
      expect(built.accounts[keys.indexOf(mint.value)].writable, isTrue);
      expect(built.accounts[keys.indexOf(source.value)].writable, isTrue);
      final bytes = built.transaction.bytes;
      expect(bytes[40], 2);
      final headers = 42 + 32 * keys.length + 8;
      expect(bytes.sublist(headers, bytes.length - 64), [
        keys.indexOf(program.address),
        3,
        10,
        0,
        keys.indexOf(program.address),
        3,
        1,
        0,
        keys.indexOf(source.value),
        keys.indexOf(mint.value),
        keys.indexOf(payer),
        15,
        ...List.filled(8, 255),
        6,
        keys.indexOf(source.value),
        keys.indexOf(solDestination),
        keys.indexOf(payer),
        9,
      ]);
      await expectLater(
        build([burn.copyWith(amount: TokenAmount(maxAmount + BigInt.one))]),
        throwsA(isA<TransactionTokenAmountOutOfRange>()),
      );
    });

    test('closes after a checked transfer for $program in IDL order', () async {
      final owner = AccountAddress(Uint8List(32)..last = 6);
      final built = await build([
        checked(program, BigInt.one),
        InstructionDraft.closeAccount(
          tokenProgram: program,
          account: source,
          destination: solDestination,
          owner: owner,
        ),
      ]);
      final keys = built.accountKeys;
      expect(built.accounts.where((a) => a.signer).map((a) => a.pubkey), [
        payer,
        owner,
      ]);
      expect(built.accounts[keys.indexOf(owner)].writable, isFalse);
      expect(built.accounts[keys.indexOf(source.value)].writable, isTrue);
      expect(built.accounts[keys.indexOf(solDestination)].writable, isTrue);
      final bytes = built.transaction.bytes;
      expect(bytes[40], 2);
      final headers = 42 + 32 * keys.length + 8;
      expect(bytes.sublist(headers + 4, headers + 8), [
        keys.indexOf(program.address),
        3,
        1,
        0,
      ]);
      // The second payload follows the four accounts and ten data bytes of TransferChecked.
      final close = headers + 8 + 4 + 10;
      expect(bytes.sublist(close, close + 4), [
        keys.indexOf(source.value),
        keys.indexOf(solDestination),
        keys.indexOf(owner),
        9,
      ]);
    });

    test(
      'builds ATA creation and checked transfer for ${program.name}',
      () async {
        final built = await build([
          InstructionDraft.createIdempotent(
            funder: payer,
            wallet: solDestination,
            tokenProgram: program,
            mint: mint,
          ),
          checked(program, maxAmount),
        ]);
        final bytes = built.transaction.bytes;
        expect(bytes[0], 0x81);
        expect(bytes[40], 2);
        final addressCount = bytes[41];
        final addresses = [
          for (var i = 0; i < addressCount; i++)
            AccountAddress(bytes.sublist(42 + 32 * i, 42 + 32 * (i + 1))),
        ];
        expect(built.accountKeys, addresses);
        expect(
          built.accounts
              .where((account) => account.signer)
              .map((account) => account.pubkey),
          [payer],
        );
        for (final account in built.accounts) {
          expect(account.source, TransactionAccountSource.transaction);
          if ([
            payer,
            source.value,
            destination.value,
          ].contains(account.pubkey)) {
            expect(account.writable, isTrue);
          } else if ([
            mint.value,
            solDestination,
            program.address,
          ].contains(account.pubkey)) {
            expect(account.writable, isFalse);
          }
        }
        final configOffset = 42 + 32 * addressCount;
        final data = ByteData.sublistView(bytes);
        expect(data.getUint32(configOffset, Endian.little), 1400000);
        expect(
          data.getUint32(configOffset + 4, Endian.little),
          64 * 1024 * 1024,
        );
        final headers = configOffset + 8;
        expect(
          addresses[bytes[headers]],
          AccountAddress.fromBase58(
            'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL',
          ),
        );
        expect(addresses[bytes[headers + 4]], program.address);
        final payload = headers + 8;
        final associated =
            await const RustAssociatedTokenAccountAddressDeriver().derive(
              wallet: solDestination,
              mint: mint,
              tokenProgram: program,
            );
        expect(addresses[bytes[payload + 1]], associated.value);
        expect(addresses[bytes[payload + 5]], program.address);
        expect(bytes[payload + 6], 1); // CreateIdempotent.
        final checkedAccounts = payload + 7;
        expect(
          [
            for (final index in bytes.sublist(
              checkedAccounts,
              checkedAccounts + 4,
            ))
              addresses[index],
          ],
          [source.value, mint.value, destination.value, payer],
        );
        expect(bytes.sublist(checkedAccounts + 4), [
          12,
          ...List.filled(8, 255),
          6,
          ...Uint8List(64),
        ]);
      },
    );
  }

  test('maps Rust validation failures to application exceptions', () async {
    await expectLater(build([]), throwsA(isA<NoTransactionInstructions>()));
    final instructions = [transfer(BigInt.one)];
    await expectLater(
      build(
        instructions,
        config: TransactionConfig(
          computeUnitLimit: ComputeUnits(BigInt.from(1400001)),
          loadedAccountsDataSizeLimit: TransactionByteSize(1024),
        ),
      ),
      throwsA(isA<InvalidComputeUnitLimit>()),
    );
    await expectLater(
      build(
        instructions,
        config: TransactionConfig(
          computeUnitLimit: ComputeUnits(BigInt.one),
          loadedAccountsDataSizeLimit: TransactionByteSize(0),
        ),
      ),
      throwsA(isA<InvalidLoadedAccountsDataSizeLimit>()),
    );
    await expectLater(
      build(List.filled(65, instructions.single)),
      throwsA(isA<TransactionBuildFailed>()),
    );
  });

  test('rejects missing resource limits and integer truncation', () async {
    final instructions = [transfer(BigInt.one)];
    await expectLater(
      build(instructions, config: const TransactionConfig()),
      throwsA(isA<InvalidComputeUnitLimit>()),
    );
    await expectLater(
      build(
        instructions,
        config: TransactionConfig(
          computeUnitLimit: ComputeUnits(BigInt.one),
        ),
      ),
      throwsA(isA<InvalidLoadedAccountsDataSizeLimit>()),
    );
    await expectLater(
      build(
        instructions,
        config: TransactionConfig(
          computeUnitLimit: ComputeUnits((BigInt.one << 32) + BigInt.one),
          loadedAccountsDataSizeLimit: TransactionByteSize(1024),
        ),
      ),
      throwsA(isA<InvalidComputeUnitLimit>()),
    );
    final overflow = maxAmount + BigInt.one;
    await expectLater(
      build([transfer(overflow)]),
      throwsA(isA<TransactionLamportsOutOfRange>()),
    );
    await expectLater(
      build([checked(TokenProgram.original, overflow)]),
      throwsA(isA<TransactionTokenAmountOutOfRange>()),
    );
    await expectLater(
      build(
        instructions,
        config: TransactionConfig(
          computeUnitLimit: ComputeUnits(BigInt.one),
          loadedAccountsDataSizeLimit: TransactionByteSize(1024),
          priorityFee: Lamports(overflow),
        ),
      ),
      throwsA(isA<TransactionLamportsOutOfRange>()),
    );
  });
}
