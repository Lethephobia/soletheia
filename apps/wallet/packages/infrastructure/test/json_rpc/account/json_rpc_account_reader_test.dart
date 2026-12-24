import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/account_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const loader = 'BPFLoaderUpgradeab1e11111111111111111111111';
  final program = AccountAddress(Uint8List(32)..first = 10);
  final data = AccountAddress(Uint8List(32)..first = 11);
  final authority = AccountAddress(Uint8List(32)..first = 12);
  final key = program.toBase58();
  late AccountRpcFixture rpc;
  late AccountReader reader;

  Uint8List programData({AccountAddress? authority}) {
    final bytes = Uint8List(45)..first = 3;
    ByteData.sublistView(bytes).setUint64(4, 123456789, Endian.little);
    if (authority != null) {
      bytes[12] = 1;
      bytes.setAll(13, authority.bytes);
    }
    return bytes;
  }

  setUp(() {
    rpc = AccountRpcFixture();
    reader = JsonRpcAccountReader(
      associatedTokenAccountAddressDeriver:
          const RustAssociatedTokenAccountAddressDeriver(),
      client: rpc.client,
      webSocketClient: rpc,
    );
  });

  test(
    'watches Core asset ownership in a mixed batch without extra lookups',
    () async {
      final core = NftStandard.coreProgram.toBase58();
      List<int> asset(AccountAddress owner) => [
        1, ...owner.bytes,
        0, // No update authority.
        4, 0, 0, 0, ...utf8.encode('Reed'),
        0, 0, 0, 0, // Empty URI.
        1, 2, 1, 0, 0, 0, 0, 0, 0, // Some(258).
      ];
      rpc.setAccount(key, core, asset(authority));
      rpc.setAccount(data.toBase58(), core, [5, ...asset(authority).skip(1)]);
      final iterator = StreamIterator(reader.watchMany({program, data}));
      addTearDown(iterator.cancel);
      expect(await iterator.moveNext(), isTrue);
      final account = iterator.current[program]! as DataAccountVariant;
      final decoded = (account.value as MplCoreAssetAccountVariant).value;
      expect(decoded.owner, authority);
      expect(decoded.seq?.value, BigInt.from(258));
      expect(
        (iterator.current[data]! as DataAccountVariant).value,
        isA<OtherDataAccountVariant>(),
      );
      expect(rpc.requests.single.method, 'getMultipleAccounts');
      expect(
        rpc.requests.single.params.first,
        unorderedEquals([key, data.toBase58()]),
      );
      expect(rpc.subscriptions, {key, data.toBase58()});

      rpc.setAccount(key, core, asset(data));
      rpc.notify(key, 100);
      expect(await iterator.moveNext(), isTrue);
      final updated = iterator.current[program]! as DataAccountVariant;
      expect((updated.value as MplCoreAssetAccountVariant).value.owner, data);
      expect(rpc.requests, hasLength(2));
      expect(rpc.requests.last.params.first, [key]);
    },
  );

  test(
    'watches creation, authority revocation, loader change, and removal',
    () async {
      final iterator = StreamIterator(reader.watchByAddress(program));
      addTearDown(iterator.cancel);
      Future<Account?> next() async {
        expect(await iterator.moveNext(), isTrue);
        return iterator.current;
      }

      expect(await next(), isNull);
      expect(rpc.subscriptions, {key});
      rpc.setAccount(key, loader, [
        2,
        0,
        0,
        0,
        ...data.bytes,
      ], executable: true);
      rpc.setAccount(
        data.toBase58(),
        loader,
        programData(authority: authority),
      );
      rpc.notify(key, 12);
      final account = (await next())! as ProgramAccountVariant;
      expect(account.address, program);
      expect(account.owner.toBase58(), loader);
      expect(account.executable, isTrue);
      expect(
        (account.value as DeployedProgramAccount).programData,
        ProgramData(
          programdataAddress: data,
          slot: 123456789,
          upgradeAuthorityAddress: authority,
        ),
      );
      expect(rpc.subscriptions, {key, data.toBase58()});
      expect(
        rpc.requests.last.params.last['minContextSlot'],
        greaterThanOrEqualTo(12),
      );
      expect(
        rpc.requests
            .where((r) => (r.params.first as List).contains(key))
            .every((r) => !r.params.last.containsKey('dataSlice')),
        isTrue,
      );

      expect(rpc.requests.last.params.last['dataSlice'], {
        'offset': 0,
        'length': 45,
      });
      rpc.requests.clear();
      rpc.setAccount(data.toBase58(), loader, programData());
      rpc.notify(data.toBase58(), 23);
      expect(
        (((await next())! as ProgramAccountVariant).value
                as DeployedProgramAccount)
            .programData!
            .upgradeAuthorityAddress,
        isNull,
      );
      expect(rpc.requests.map((r) => r.params.first), [
        [data.toBase58()],
      ]);

      expect(rpc.requests.single.params.last['minContextSlot'], 100);

      rpc.setAccount(
        key,
        'NativeLoader1111111111111111111111111111111',
        utf8.encode('solana_system_program'),
        executable: true,
      );
      rpc.reconnect();
      expect(
        ((await next())! as ProgramAccountVariant).value,
        isA<BuiltinProgramAccount>().having(
          (program) => program.name?.value,
          'registration name',
          'solana_system_program',
        ),
      );
      expect(rpc.subscriptions, {key});
      rpc.accounts.remove(key);
      rpc.notify(key, 30);
      expect(await next(), isNull);
      await iterator.cancel();
      expect(rpc.subscriptions, isEmpty);
    },
  );

  test('keeps the ProgramData context slot for the next root read', () async {
    rpc.setAccount(key, loader, [2, 0, 0, 0, ...data.bytes], executable: true);
    rpc.setAccount(data.toBase58(), loader, programData());
    final iterator = StreamIterator(reader.watchByAddress(program));
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);

    rpc.requests.clear();
    rpc.contextSlot = 125;
    rpc.setAccount(data.toBase58(), loader, programData(authority: authority));
    rpc.notify(data.toBase58(), 110);
    expect(await iterator.moveNext(), isTrue);
    expect(rpc.requests.single.params.last['minContextSlot'], 110);

    rpc.requests.clear();
    rpc.accounts.remove(key);
    rpc.notify(key, 115);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isNull);
    expect(rpc.requests.first.params.last['minContextSlot'], 125);
  });

  test('batches roots and header slices, then reads only dirty keys', () async {
    final other = AccountAddress(Uint8List(32)..last = 99);
    final secondData = AccountAddress(Uint8List(32)..last = 100);
    for (final (root, header) in [(program, data), (other, secondData)]) {
      rpc.setAccount(root.toBase58(), loader, [
        2,
        0,
        0,
        0,
        ...header.bytes,
      ], executable: true);
      rpc.setAccount(
        header.toBase58(),
        loader,
        programData(authority: authority),
      );
    }
    final iterator = StreamIterator(
      reader.watchMany({program, other, authority}),
    );
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current.keys, unorderedEquals([program, other, authority]));
    expect(iterator.current[authority], isNull);
    expect(rpc.requests.map((r) => r.method), [
      'getMultipleAccounts',
      'getMultipleAccounts',
    ]);
    expect(rpc.requests.first.params.first, [
      key,
      other.toBase58(),
      authority.toBase58(),
    ]);
    expect(rpc.requests.last.params.first, [
      data.toBase58(),
      secondData.toBase58(),
    ]);
    expect(rpc.requests.last.params.last['dataSlice'], {
      'offset': 0,
      'length': 45,
    });
    expect(rpc.requests.last.params.last['minContextSlot'], 100);
    rpc.requests.clear();
    rpc.setAccount(data.toBase58(), loader, programData());
    rpc.setAccount(secondData.toBase58(), loader, programData());
    rpc.contextSlot = 111;
    rpc.notify(data.toBase58(), 110);
    rpc.notify(secondData.toBase58(), 111);
    expect(await iterator.moveNext(), isTrue);
    expect(rpc.requests.single.params.first, [
      data.toBase58(),
      secondData.toBase58(),
    ]);
    expect(rpc.requests.single.params.last['minContextSlot'], 111);
  });

  test(
    'limits each RPC to 100 unique keys, and skips empty requests',
    () async {
      expect(await reader.watchMany({}).single, isEmpty);
      expect(rpc.requests, isEmpty);
      final addresses = {
        for (var i = 0; i < 101; i++) AccountAddress(Uint8List(32)..last = i),
      };
      expect(
        (await reader.watchMany(addresses).first).keys,
        unorderedEquals(addresses),
      );
      expect(rpc.requests.map((r) => (r.params.first as List).length), [
        100,
        1,
      ]);
    },
  );

  test('preserves u64 lamports and reclassifies accounts with or without rentEpoch', () async {
    const system = '11111111111111111111111111111111';
    final max = (BigInt.one << 64) - BigInt.one;
    rpc.setAccount(key, system, [8, 7]);
    rpc.accounts[key]!.addAll({'rentEpoch': max, 'lamports': max - BigInt.one});
    final iterator = StreamIterator(reader.watchByAddress(program));
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    final account = iterator.current!;
    expect(account, isA<SystemAccountVariant>());
    expect(account.address, program);
    expect(account.lamports.value, max - BigInt.one);
    expect(account.data.bytes, [8, 7]);
    expect(rpc.requests, hasLength(1));
    rpc.setAccount(key, authority.toBase58(), [4, 5]);
    rpc.contextSlot = 101;
    rpc.notify(key, 101);
    expect(await iterator.moveNext(), isTrue);
    expect(
      (iterator.current! as DataAccountVariant).value,
      isA<OtherDataAccountVariant>(),
    );
    expect(iterator.current!.owner, authority);
    expect(iterator.current!.data.bytes, [4, 5]);
    expect(rpc.subscriptions, {key});
    expect(rpc.requests, hasLength(2));
  });

  group('external metadata', () {
    final target = OtherDataAccount(
      address: data,
      owner: program,
      lamports: Lamports(BigInt.one),
      data: AccountData(Uint8List.fromList([23, 45])),
    );
    final mint = MintAccountAddress(AccountAddress(Uint8List(32)..first = 13));
    final fields = [
      ...authority.bytes,
      ...mint.value.bytes,
      3,
      0,
      0,
      0,
      ...utf8.encode('USD'),
      1,
      0,
      0,
      0,
      ...utf8.encode('U'),
      ...Uint8List(8),
    ];

    Map<String, Object?> emitted(AccountAddress owner, List<int> bytes) {
      return {
        'err': null,
        'returnData': {
          'programId': owner.toBase58(),
          'data': [base64Encode(bytes), 'base64'],
        },
      };
    }

    setUp(() {
      rpc.slotLeader = authority.toBase58();
    });

    test('reads the emitted mint directly without fetching or validating a pointer', () async {
      rpc.simulation = emitted(program, fields);
      final metadata = await reader.readExternalMetadata(target);
      expect(metadata?.mint, mint);
      expect(metadata?.metadata.name.value, 'USD');
      expect(metadata?.metadata.updateAuthority, authority);
      expect(
        metadata?.metadata.source,
        TokenMetadataSource.emit(address: data, owner: program),
      );
      expect(metadata?.data, target.data);
      expect(metadata?.lamports, target.lamports);
      expect(rpc.requests.map((request) => request.method), [
        'getSlotLeader',
        'simulateTransaction',
      ]);
      final message = base64Decode(rpc.requests.last.params.first as String);
      expect(message.sublist(101, 133), data.bytes);
      expect(message.sublist(133, 165), program.bytes);
    });

    test(
      'returns null for unsupported, malformed or foreign return data',
      () async {
        for (final response in [
          {'err': 'InvalidInstructionData'},
          emitted(program, [1, 2]),
          emitted(authority, fields),
        ]) {
          rpc.simulation = response;
          expect(await reader.readExternalMetadata(target), isNull);
        }
      },
    );

    test('distinguishes RPC failure from an unsupported account', () async {
      rpc.status = 503;
      await expectLater(
        reader.readExternalMetadata(target),
        throwsA(isA<AccountReadFailed>()),
      );
    });
  });

  test('invalid or missing ProgramData is an error, and an identical recovery is emitted', () async {
    rpc.setAccount(key, loader, [2, 0, 0, 0, ...data.bytes], executable: true);
    rpc.setAccount(data.toBase58(), loader, programData());
    final events = reader
        .watchByAddress(program)
        .transform(
          StreamTransformer<Account?, Object?>.fromHandlers(
            handleData: (value, sink) => sink.add(value),
            handleError: (Object error, StackTrace stack, sink) {
              sink.add(error);
            },
          ),
        );
    final iterator = StreamIterator(events);
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    final original = iterator.current;
    for (final invalid in [null, Uint8List(10), programData()..[12] = 2]) {
      if (invalid == null) {
        rpc.accounts.remove(data.toBase58());
      } else {
        rpc.setAccount(data.toBase58(), loader, invalid);
      }
      rpc.notify(data.toBase58(), 20);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isA<AccountReadFailed>());
    }
    rpc.setAccount(data.toBase58(), loader, programData());
    rpc.reconnect();
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, original);
  });
}
