import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/account/account_decoder.dart';
import 'package:infrastructure/src/json_rpc/json_rpc_account_data.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const decoder = AccountDecoder(
    RustAssociatedTokenAccountAddressDeriver(),
  );
  const system = '11111111111111111111111111111111';
  final owner = AccountAddress.fromBase58(system);
  final mint = MintAccountAddress(
    AccountAddress.fromBase58('So11111111111111111111111111111111111111112'),
  );
  final address = AccountAddress(Uint8List(32)..last = 9);
  final maxU64 = (BigInt.one << 64) - BigInt.one;

  JsonRpcAccountData info(
    String programId,
    Uint8List bytes, {
    AccountAddress? key,
    bool executable = false,
  }) {
    return JsonRpcAccountData(
      address: key ?? address,
      owner: AccountAddress.fromBase58(programId),
      lamports: Lamports(BigInt.one),
      executable: executable,
      data: AccountData(bytes),
    );
  }

  test(
    'keeps system-owned data and recognizes executable accounts first',
    () async {
      final bytes = Uint8List(80)..last = 4;
      final account = await decoder.read(info(system, bytes));
      expect(
        account,
        Account.system(
          SystemAccount(
            address: address,
            lamports: Lamports(BigInt.one),
            data: AccountData(bytes),
          ),
        ),
      );
      expect(account.owner, owner);
      expect(account.executable, isFalse);
      bytes.last = 5;
      expect(account.data.bytes.last, 4);
      expect(account.data.space, 80);
      expect(
        await decoder.read(info(system, bytes, executable: true)),
        isA<ProgramAccountVariant>(),
      );
    },
  );

  group('Metaplex Core AssetV1', () {
    final core = NftStandard.coreProgram.toBase58();
    final holder = AccountAddress(Uint8List(32)..first = 7);
    final authority = AccountAddress(Uint8List(32)..last = 13);

    List<int> string(String value) {
      final bytes = utf8.encode(value);
      final length = ByteData(4)..setUint32(0, bytes.length, Endian.little);
      return [...length.buffer.asUint8List(), ...bytes];
    }

    test('keeps the asset owner separate from the program and preserves plugin bytes', () async {
      final uri = 'https://example.test/${'a' * 256}.json';
      final base = [
        1,
        ...holder.bytes,
        2,
        ...authority.bytes,
        ...string('Iris 🌿 #17'),
        ...string(uri),
        1,
        ...List.filled(8, 255),
      ];
      final offset = ByteData(8)..setUint64(0, base.length + 9, Endian.little);
      final bytes = Uint8List.fromList([
        ...base,
        3, ...offset.buffer.asUint8List(), // PluginHeaderV1
        4, ...List.filled(8, 0), // PluginRegistryV1 with empty registries
      ]);
      final result =
          await decoder.read(info(core, bytes)) as DataAccountVariant;
      final asset = (result.value as MplCoreAssetAccountVariant).value;
      expect(result.address, address);
      expect(result.owner, NftStandard.coreProgram);
      expect(result.executable, isFalse);
      expect(result.data.bytes, bytes);
      expect(result.lamports, Lamports(BigInt.one));
      expect(asset.address, NftAssetId(address));
      expect(asset.owner, holder);
      expect(
        asset.updateAuthority,
        MplCoreUpdateAuthority.collection(authority),
      );
      expect(asset.name, const TokenName('Iris 🌿 #17'));
      expect(asset.uri, TokenMetadataUri.tryParse(uri));
      expect(asset.seq, MplCoreAssetSequence(maxU64));
    });

    test(
      'distinguishes direct and absent authority, zero and absent seq',
      () async {
        final direct = Uint8List.fromList([
          1,
          ...holder.bytes,
          1,
          ...authority.bytes,
          ...string('Reed'),
          ...string('ipfs://example/metadata.json'),
          1,
          ...List.filled(8, 0),
        ]);
        final result =
            await decoder.read(info(core, direct)) as DataAccountVariant;
        final asset = (result.value as MplCoreAssetAccountVariant).value;
        expect(
          asset.updateAuthority,
          MplCoreUpdateAuthority.address(authority),
        );
        expect(asset.uri?.value.scheme, 'ipfs');
        expect(asset.seq, MplCoreAssetSequence(BigInt.zero));

        final minimal = Uint8List.fromList([
          1,
          ...holder.bytes,
          0,
          ...string(''),
          ...string(''),
          0,
        ]);
        final other =
            await decoder.read(info(core, minimal)) as DataAccountVariant;
        final immutable = (other.value as MplCoreAssetAccountVariant).value;
        expect(immutable.updateAuthority, const MplCoreUpdateAuthority.none());
        expect(immutable.name, const TokenName(''));
        expect(immutable.uri, isNull);
        expect(immutable.seq, isNull);
      },
    );

    test(
      'rejects other programs, non-asset keys and malformed Borsh data',
      () async {
        final prefix = [1, ...holder.bytes];
        final fields = [0, ...string('Reed'), ...string('')];
        final valid = Uint8List.fromList([
          ...prefix,
          ...fields,
          1,
          ...List.filled(8, 0),
        ]);
        expect(
          await decoder.read(info(core, valid, executable: true)),
          isA<ProgramAccountVariant>(),
        );
        final foreign = await decoder.read(
          info(holder.toBase58(), valid),
        ) as DataAccountVariant;
        expect(foreign.value, isA<OtherDataAccountVariant>());
        for (final bytes in <List<int>>[
          for (final key in [0, 2, 3, 4, 5, 6, 255]) [key, ...valid.skip(1)],
          for (var end = 0; end < valid.length; end++)
            Uint8List.sublistView(valid, 0, end),
          [...prefix, 3, ...authority.bytes, ...string('A'), ...string(''), 0],
          [...prefix, 0, 255, 255, 255, 255],
          [...prefix, 0, 1, 0, 0, 0, 255, ...string(''), 0],
          [...prefix, ...fields, 2],
        ]) {
          final account = await decoder.read(
            info(core, Uint8List.fromList(bytes)),
          ) as DataAccountVariant;
          expect(
            account.value,
            isA<OtherDataAccountVariant>(),
            reason: 'bytes: $bytes',
          );
          expect(account.data.bytes, bytes);
        }
      },
    );
  });

  for (final program in TokenProgram.values) {
    test('decodes registered multisig signers for ${program.name}', () async {
      for (final (required, count) in [(1, 6), (11, 11)]) {
        final signers = [
          for (var i = 0; i < count; i++)
            AccountAddress(Uint8List(32)..first = i + 1),
        ];
        final bytes = Uint8List(355)
          ..fillRange(3, 355, 0xff)
          ..setAll(0, [required, count, 1]);
        for (var i = 0; i < count; i++) {
          bytes.setAll(3 + i * 32, signers[i].bytes);
        }
        final account = await decoder.read(
          info(program.programId, bytes),
        ) as DataAccountVariant;
        final payload = (account.value as TokenMultisigAccountVariant).value;
        expect(account.address, address);
        expect(account.owner, program.address);
        expect(account.lamports.value, BigInt.one);
        expect(account.data.bytes, bytes);
        expect(payload.program, program);
        expect(payload.numRequiredSigners, required);
        expect(payload.signers, signers);
      }
    });

    test('decodes a mint owned by ${program.name}', () async {
      final bytes = Uint8List(82)
        ..[44] = 9
        ..[45] = 1;
      bytes.fillRange(36, 44, 255);
      final account = await decoder.read(
        info(program.programId, bytes),
      ) as DataAccountVariant;
      final payload = (account.value as MintAccountVariant).value;
      expect(payload.address.value, address);
      expect(account.address, address);
      expect(account.owner, program.address);
      expect(account.data.bytes, bytes);
      expect(account.lamports.value, BigInt.one);
      expect(payload.program, program);
      expect(payload.decimals.value, 9);
      expect(payload.supply.value, maxU64);
    });

    test(
      'decodes a frozen ${program.name} ATA and keeps its token owner separate',
      () async {
        final extended = program == TokenProgram.token2022;
        final ata = AccountAddress.fromBase58(
          extended
              ? '2sZUUBGq1i6aE47ZoxCaCW89jmYm2EXLPPmNMgMDXHMS'
              : 'aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs',
        );
        final bytes = Uint8List(extended ? 170 : 165)
          ..setAll(0, mint.value.bytes)
          ..setAll(32, owner.bytes)
          ..fillRange(64, 72, 255)
          ..[108] = 2;
        if (extended) {
          bytes[165] = 2;
          bytes[166] = 7; // ImmutableOwner, zero-length extension.
        }
        final account = await decoder.read(
          info(program.programId, bytes, key: ata),
        ) as DataAccountVariant;
        final payload = (account.value as TokenAccountVariant).value;
        expect(account.owner.toBase58(), program.programId);
        expect(account.address, ata);
        expect(account.data.bytes, bytes);
        expect(payload.owner, owner);
        expect(payload.mint, mint);
        expect(payload.address.value, ata);
        expect(payload.amount.value, maxU64);
        expect(payload.isNative, isNull);
        expect(payload.delegatedAmount, TokenAmount(BigInt.zero));
        expect(payload.closeAuthority, isNull);
        expect(payload.isAssociated, isTrue);
      },
    );

    test(
      'decodes the ${program.name} native reserve and authorities',
      () async {
        final delegate = AccountAddress(Uint8List(32)..last = 3);
        final closeAuthority = AccountAddress(
          Uint8List.fromList(List.generate(32, (i) => i + 1)),
        );
        final extended = program == TokenProgram.token2022;
        final bytes = Uint8List(extended ? 170 : 165)
          ..setAll(0, mint.value.bytes)
          ..setAll(32, owner.bytes)
          ..[72] = 1
          ..setAll(76, delegate.bytes)
          ..[108] = 1
          ..[109] = 1
          ..fillRange(121, 129, 0xff)
          ..[129] = 1
          ..setAll(133, closeAuthority.bytes);
        ByteData.sublistView(bytes).setUint64(113, 2039280, Endian.little);
        if (extended) {
          bytes[165] = 2;
          bytes[166] = 7;
        }
        final account = await decoder.read(
          info(program.programId, bytes),
        ) as DataAccountVariant;
        final payload = (account.value as TokenAccountVariant).value;
        expect(payload.isNative, Lamports(BigInt.from(2039280)));
        expect(payload.delegatedAmount, TokenAmount(maxU64));
        expect(payload.delegate, delegate);
        expect(payload.closeAuthority, closeAuthority);
      },
    );

    test(
      'honors ${program.name} option tags even with stale payloads',
      () async {
        final bytes = Uint8List(165)
          ..[108] = 1
          ..fillRange(113, 121, 0xff)
          ..fillRange(133, 165, 0xff);
        final account = await decoder.read(
          info(program.programId, bytes),
        ) as DataAccountVariant;
        final payload = (account.value as TokenAccountVariant).value;
        expect(payload.isNative, isNull);
        expect(payload.closeAuthority, isNull);

        for (final offset in [109, 129]) {
          final invalid = Uint8List.fromList(bytes)..[offset + 1] = 1;
          final result = await decoder.read(
            info(program.programId, invalid),
          ) as DataAccountVariant;
          expect(result.value, isA<OtherDataAccountVariant>());
        }
      },
    );
  }

  test('keeps TokenMetadata in its Token-2022 mint', () async {
    final fields = [
      ...Uint8List(32),
      ...address.bytes,
      1,
      0,
      0,
      0,
      65,
      1,
      0,
      0,
      0,
      66,
      ...Uint8List(8),
    ];
    final bytes =
        Uint8List.fromList([
            ...Uint8List(166),
            19,
            0,
            fields.length,
            0,
            ...fields,
          ])
          ..[45] = 1
          ..[165] = 1;
    final account = await decoder.read(
      info(TokenProgram.token2022.programId, bytes),
    ) as DataAccountVariant;
    final payload = (account.value as MintAccountVariant).value;
    final extension =
        payload.extensionOf(MintExtensionType.tokenMetadata)!.value
            as MintExtensionTokenMetadata;
    expect(extension.name.value, 'A');
    expect(extension.symbol.value, 'B');
  });

  test(
    'decodes a standalone Metaplex metadata account with its mint',
    () async {
      List<int> string(String value) {
        final bytes = utf8.encode(value);
        return [bytes.length, 0, 0, 0, ...bytes];
      }

      final bytes = Uint8List.fromList([
        4,
        ...owner.bytes,
        ...mint.value.bytes,
        ...string('Dollar'),
        ...string('USD'),
        ...string('https://example.com/token'),
        0,
        0,
        0,
        0,
        1,
      ]);
      final account = await decoder.read(
        info(TokenMetadataSource.metaplexProgramId, bytes),
      ) as DataAccountVariant;
      final payload = (account.value as TokenMetadataAccountVariant).value;
      expect(account.address, address);
      expect(account.owner.toBase58(), TokenMetadataSource.metaplexProgramId);
      expect(account.data.bytes, bytes);
      expect(payload.mint, mint);
      expect(payload.metadata.name.value, 'Dollar');
      expect(payload.metadata.source.address, address);
      expect(payload.metadata.updateAuthority, owner);
    },
  );

  test(
    'preserves bytes of unknown layouts even under recognized owners',
    () async {
      for (final (owner, bytes) in [
        (TokenMetadataSource.metaplexProgramId, Uint8List(100)..first = 6),
        (TokenMetadataSource.metaplexProgramId, Uint8List(3)..first = 4),
        (TokenProgram.original.programId, Uint8List(165)..[108] = 9),
        (
          TokenProgram.token2022.programId,
          Uint8List(355)
            ..[45] = 1
            ..[165] = 1,
        ),
        (
          TokenProgram.token2022.programId,
          Uint8List(355)
            ..[108] = 1
            ..[165] = 2,
        ),
        (address.toBase58(), Uint8List(82)..[45] = 1),
      ]) {
        final account = await decoder.read(info(owner, bytes));
        expect(
          (account as DataAccountVariant).value,
          isA<OtherDataAccountVariant>(),
        );
        expect(account.data.bytes, bytes);
      }
    },
  );

  test(
    'requires token ownership and a valid initialized multisig layout',
    () async {
      for (final (program, length, header) in [
        (address.toBase58(), 355, [1, 6, 1]),
        (TokenProgram.original.programId, 354, [1, 6, 1]),
        (TokenProgram.token2022.programId, 356, [1, 6, 1]),
        (TokenProgram.token2022.programId, 355, [1, 6, 0]),
        (TokenProgram.original.programId, 355, [1, 6, 2]),
        (TokenProgram.original.programId, 355, [0, 6, 1]),
        (TokenProgram.token2022.programId, 355, [1, 0, 1]),
        (TokenProgram.token2022.programId, 355, [3, 2, 1]),
        (TokenProgram.original.programId, 355, [1, 12, 1]),
      ]) {
        final bytes = Uint8List(length)..setAll(0, header);
        final account = await decoder.read(info(program, bytes));
        expect(
          (account as DataAccountVariant).value,
          isA<OtherDataAccountVariant>(),
        );
        expect(account.data.bytes, bytes);
      }
    },
  );
}
