import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/json_rpc/token/simulate_metadata_emit.dart';
import 'package:test/test.dart';

class _Socket extends JsonRpcWebSocketClient {
  _Socket()
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const RustJsonDeserializer(),
      );

  Set<String> addresses = {};
  late void Function(String) notify;
  bool subscribed = false;
  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    addresses = requests.keys.cast<String>().toSet();
    final events = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () {
        subscribed = false;
      },
    );
    subscribed = true;
    notify = (address) {
      final key = requests.keys.firstWhere((key) => key == address);
      final slot = requests[key]!.decodeNotification({
        'context': {'slot': 12},
      });
      events.add(JsonRpcNotification(key, slot));
    };
    return events.stream;
  }
}

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const program = 'TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb';
  const metaplex = 'metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s';
  final mint = MintAccountAddress(AccountAddress(Uint8List(32)));
  final mintAddress = base58.encode(mint.value.bytes);
  final external = Uint8List.fromList(List.filled(32, 7));
  final other = Uint8List.fromList(List.filled(32, 8));
  List<int> string(String text) {
    final encoded = utf8.encode(text);
    return [encoded.length, 0, 0, 0, ...encoded];
  }

  List<int> fields(String name) {
    return [
      ...string(name),
      ...string('T'),
      ...string('https://example.com/token.json'),
    ];
  }

  Map<String, Object> account(String owner, List<int> bytes) {
    return {
      'lamports': 456,
      'executable': false,
      'owner': owner,
      'data': [base64Encode(bytes), 'base64'],
    };
  }

  List<int> metadata(String name, {Map<String, String> additional = const {}}) {
    return [
      ...Uint8List(32),
      ...mint.value.bytes,
      ...fields(name),
      additional.length,
      0,
      0,
      0,
      for (final entry in additional.entries) ...[
        ...string(entry.key),
        ...string(entry.value),
      ],
    ];
  }

  Map<String, Object> mintAccount(Uint8List pointer, {String? inline}) {
    final bytes = metadata(inline ?? '');
    return account(program, [
      ...(Uint8List(165)
        ..[44] = 6
        ..[45] = 1),
      1,
      18,
      0,
      64,
      0,
      ...Uint8List(32),
      ...pointer,
      if (inline != null) ...[19, 0, bytes.length, 0, ...bytes],
    ]);
  }

  test('batches mint and PDA, follows pointer changes, validates mint and falls back', () async {
    // A nonzero mint distinguishes a self pointer from a null optional pubkey.
    final self = MintAccountAddress(AccountAddress(other));
    final selfAddress = base58.encode(other);
    final records = <String, Map<String, Object>>{
      mintAddress: mintAccount(external),
    };
    final requests = <List<String>>[];
    final externalAddress = base58.encode(external);
    final authority = AccountAddress(Uint8List(32)..last = 91);
    const emittedFields = {
      'project': 'Emitted',
      'Description': 'A token',
      'description': 'Other case',
      'website': '  arbitrary value  ',
      'image': 'not a URI',
      'empty': '',
    };
    final payload = metadata('External', additional: emittedFields)
      ..setRange(0, 32, authority.bytes);
    final owner = base58.encode(Uint8List(32)..first = 42);
    records[externalAddress] = account(owner, [
      1,
      2,
    ]); // Arbitrary storage layout.
    var emittedBy = owner;
    var large = false;
    final largePayload = [...metadata('Large'), ...Uint8List(1024)];
    const additional = {'website': 'https://reed.example', 'network': 'Devnet'};
    final inline = metadata('Inline', additional: additional);
    inline.setRange(0, 32, authority.bytes);
    inline.setRange(32, 64, other);
    records[selfAddress] = account(program, [
      ...(Uint8List(165)
        ..[44] = 6
        ..[45] = 1),
      1,
      18,
      0,
      64,
      0,
      ...Uint8List(32),
      ...other,
      19,
      0,
      inline.length,
      0,
      ...inline,
    ]);
    final socket = _Socket();
    final client = MockClient((request) async {
      final rpc = jsonDecode(request.body) as Map;
      http.Response reply(Object result) => http.Response(
        jsonEncode({'id': rpc['id'], 'jsonrpc': '2.0', 'result': result}),
        200,
      );
      if (rpc['method'] == 'getSlotLeader') {
        return reply(base58.encode(Uint8List(32)..first = 12));
      }
      if (rpc['method'] == 'simulateTransaction') {
        expect(rpc['params'][1]['minContextSlot'], 100);
        final transaction = base64Decode(rpc['params'][0] as String);
        expect(rpc['params'][1]['sigVerify'], false);
        expect(rpc['params'][1]['replaceRecentBlockhash'], true);
        expect(transaction.sublist(101, 133), external);
        expect(base58.encode(transaction.sublist(133, 165)), owner);
        final data = transaction.sublist(202);
        expect(data.sublist(0, 8), [250, 166, 180, 250, 13, 12, 184, 70]);
        List<int> bytes = payload;
        if (large) {
          if (data[8] == 0) {
            return reply({
              'context': {'slot': 100},
              'value': {'err': 'too large'},
            });
          }
          final offsets = ByteData.sublistView(transaction, 202);
          bytes = largePayload.sublist(
            offsets.getUint64(9, Endian.little),
            offsets.getUint64(18, Endian.little),
          );
        }
        return reply({
          'context': {'slot': 100},
          'value': {
            'err': null,
            'returnData': {
              'programId': emittedBy,
              'data': [base64Encode(bytes), 'base64'],
            },
          },
        });
      }
      expect(rpc['method'], 'getMultipleAccounts');
      final addresses = List<String>.from(rpc['params'][0] as List);
      expect(rpc['params'][1]['minContextSlot'], requests.isEmpty ? 0 : 100);
      requests.add(addresses);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {
            'context': {'slot': 100},
            'value': [
              for (final address in addresses)
                records[address] ??
                    account(metaplex, [
                      4,
                      ...Uint8List(32),
                      ...mint.value.bytes,
                      ...fields('Fallback\u0000'),
                    ]),
            ],
          },
        }),
        200,
      );
    });
    final reader = JsonRpcMintAccountReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: JsonRpcClient(
        Uri.parse('http://localhost'),
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
      webSocketClient: socket,
    );
    final stream = StreamIterator(reader.watchMany({mint, self}));
    addTearDown(stream.cancel);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current[mint]?.metadata?.name.value, 'External');
    expect(stream.current[mint]?.metadata?.updateAuthority, authority);
    expect(
      stream.current[mint]?.metadata?.additionalMetadata,
      TokenAdditionalMetadata(emittedFields),
    );
    expect(stream.current[mint]?.hasTokenMetadataExtension, isFalse);
    expect(stream.current[mint]?.program, TokenProgram.token2022);
    expect(stream.current[mint]?.decimals, TokenDecimals(6));
    expect(stream.current[self]?.metadata?.name.value, 'Inline');
    final inlineFields = TokenAdditionalMetadata(additional);
    expect(stream.current[self]?.metadata?.additionalMetadata, inlineFields);
    expect(stream.current[self]?.metadata?.updateAuthority, authority);
    expect(stream.current[self]?.hasTokenMetadataExtension, isTrue);
    expect(stream.current[self]?.extensions, [
      MintExtension.known(
        MintExtensionType.metadataPointer,
        value: MintExtensionValue.metadataPointer(metadataAddress: self.value),
      ),
      MintExtension.known(
        MintExtensionType.tokenMetadata,
        value: MintExtensionValue.tokenMetadata(
          const TokenName('Inline'),
          const TokenSymbol('T'),
          TokenMetadataUri.tryParse('https://example.com/token.json'),
          additionalMetadata: inlineFields,
          updateAuthority: authority,
        ),
      ),
    ]);
    expect(
      stream.current[mint]?.metadata?.source,
      TokenMetadataSource.metadataPointer(
        address: AccountAddress(external),
        owner: AccountAddress(base58.decode(owner)),
      ),
    );
    expect(
      stream.current[self]?.metadata?.source,
      TokenMetadataSource.metadataPointer(
        address: self.value,
        owner: AccountAddress(base58.decode(program)),
      ),
    );
    expect(requests.first.length, 4);
    expect(requests.last, [externalAddress]);
    large = true;
    socket.notify(externalAddress);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current[mint]?.metadata?.name.value, 'Large');
    expect(stream.current[mint]?.metadata?.updateAuthority, isNull);
    emittedBy = program;
    socket.notify(externalAddress);
    expect(await stream.moveNext(), isTrue);
    final pda = requests.first[2];
    expect(
      stream.current[mint]?.metadata?.source,
      TokenMetadataSource.metaplex(
        address: AccountAddress(base58.decode(pda)),
        owner: AccountAddress(base58.decode(metaplex)),
      ),
    );
    expect(
      stream.current[mint]?.metadata?.updateAuthority,
      AccountAddress(Uint8List(32)),
    );
    expect(stream.current[mint]?.metadata?.isMutable, isNull);
    records[mintAddress] = mintAccount(base58.decode(pda));
    socket.notify(mintAddress);
    expect(await stream.moveNext(), isTrue);
    expect(
      stream.current[mint]?.metadata?.source,
      TokenMetadataSource.metadataPointer(
        address: AccountAddress(base58.decode(pda)),
        owner: AccountAddress(base58.decode(metaplex)),
      ),
    );
    records[mintAddress] = mintAccount(other);
    socket.notify(mintAddress);
    expect(await stream.moveNext(), isTrue);
    expect(
      stream.current[mint]?.metadata?.name.value,
      'Fallback',
    ); // Pointer data belongs to another mint.
    expect(
      stream.current[mint]?.metadata?.source,
      TokenMetadataSource.metaplex(
        address: AccountAddress(base58.decode(pda)),
        owner: AccountAddress(base58.decode(metaplex)),
      ),
    );
    expect(socket.addresses, isNot(contains(externalAddress)));
    expect(requests.last, [mintAddress]);
    await stream.cancel();
    expect(socket.subscribed, isFalse);
  });

  test('keeps Metaplex mints in the raw reader and classifies their canonical metadata or legacy edition', () async {
    final mints = [
      for (var i = 1; i <= 11; i++)
        MintAccountAddress(AccountAddress(Uint8List(32)..last = i)),
    ];
    final metadataAccounts = <String, Map<String, Object>>{};
    final mintKeys = {for (final m in mints) m.value.toBase58()};
    final editions = <String, Map<String, Object>>{};
    final socket = _Socket();
    late List<String> pdas;
    late List<String> editionKeys;
    final client = MockClient((request) async {
      final rpc = jsonDecode(request.body) as Map;
      final keys = List<String>.from(rpc['params'][0] as List);
      if (keys.length == 2 * mints.length) {
        pdas = keys.skip(mints.length).toList();
        for (final (i, m) in mints.indexed) {
          final data = [
            4, ...external, ...m.value.bytes, ...fields('Mint'),
            0, 0, // fee
            1, 1, 0, 0, 0, ...Uint8List(34), // one creator
            0, i.isEven ? 1 : 0, 1, 254, // primary sale, mutable, edition nonce
            if (i < 6) ...[1, i] else 0,
          ];
          metadataAccounts[pdas[i]] = account(metaplex, data);
        }
      } else if (keys.length == 5) {
        editionKeys = keys;
        for (final (i, key) in keys.indexed) {
          editions[key] = account(i == 4 ? program : metaplex, [
            [1, 2, 6, 7, 6][i],
            ...Uint8List(50),
          ]);
        }
      }
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {
            'context': {'slot': 100},
            'value': [
              for (final key in keys)
                if (mintKeys.contains(key))
                  account(
                    TokenProgram.original.programId,
                    Uint8List(82)
                      ..[36] = 1
                      ..[45] = 1,
                  )
                else
                  metadataAccounts[key] ?? editions[key],
            ],
          },
        }),
        200,
      );
    });
    final reader = JsonRpcMintAccountReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: JsonRpcClient(
        Uri.parse('http://localhost'),
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
      webSocketClient: socket,
    );
    final stream = StreamIterator(reader.watchMany(mints.toSet()));
    addTearDown(stream.cancel);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.keys, unorderedEquals(mints));
    for (final (index, mint) in mints.indexed) {
      expect(
        stream.current[mint]?.metadata?.updateAuthority,
        AccountAddress(external),
      );
      expect(stream.current[mint]?.metadata?.isMutable, index.isEven);
    }
    expect(
      [for (final m in mints) stream.current[m]!.isMetaplexNft],
      [true, false, false, true, true, true, true, true, true, false, false],
    );
    expect(socket.addresses, containsAll(editionKeys));
    editions.remove(editionKeys.first);
    socket.notify(editionKeys.first);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current[mints[6]]!.isNonFungible, isFalse);
  });

  test(
    'publishes extension-only changes from the existing mint subscription',
    () async {
      var paused = true;
      final requests = <List<String>>[];
      final socket = _Socket();
      final client = MockClient((request) async {
        final rpc = jsonDecode(request.body) as Map;
        expect(rpc['method'], 'getMultipleAccounts');
        final keys = List<String>.from(rpc['params'][0] as List);
        requests.add(keys);
        return http.Response(
          jsonEncode({
            'jsonrpc': '2.0',
            'id': rpc['id'],
            'result': {
              'context': {'slot': 100},
              'value': [
                for (final key in keys)
                  if (key == mintAddress)
                    account(program, [
                      ...(Uint8List(166)
                        ..[45] = 1
                        ..[165] = 1),
                      9, 0, 0, 0, // NonTransferable marker with no payload.
                      44, 1, 2, 0, 12, 34, // Unknown type 300.
                      26, 0, 33, 0, ...Uint8List(32), if (paused) 1 else 0,
                      0, 0, 0, 0, // Uninitialized padding.
                    ])
                  else
                    null,
              ],
            },
          }),
          200,
        );
      });
      final reader = JsonRpcMintAccountReader(
        metadataAddressDeriver: const RustMetadataAddressDeriver(),
        client: JsonRpcClient(
          Uri.parse('http://localhost'),
          deserializer: const RustJsonDeserializer(),
          client: client,
        ),
        webSocketClient: socket,
      );
      final stream = StreamIterator(reader.watchMany({mint}));
      addTearDown(stream.cancel);
      expect(await stream.moveNext(), isTrue);
      expect(stream.current[mint]!.extensions, [
        const MintExtension.known(
          MintExtensionType.nonTransferable,
          value: MintExtensionValue.nonTransferable(),
        ),
        MintExtension.unknown(MintExtensionTypeId(300)),
        const MintExtension.known(
          MintExtensionType.pausable,
          value: MintExtensionValue.pausable(paused: true),
        ),
      ]);
      paused = false;
      socket.notify(mintAddress);
      expect(await stream.moveNext(), isTrue);
      expect(
        stream.current[mint]!.extensions.last,
        const MintExtension.known(
          MintExtensionType.pausable,
          value: MintExtensionValue.pausable(paused: false),
        ),
      );
      expect(requests, [
        hasLength(2),
        [mintAddress],
      ]);
    },
  );

  for (final tokenProgram in TokenProgram.values) {
    test(
      'watches supply and authority changes for ${tokenProgram.name}',
      () async {
        final bytes = tokenProgram == TokenProgram.token2022
            ? (Uint8List(166)..[165] = 1)
            : Uint8List(82);
        bytes
          ..[45] = 1
          ..[0] = 1
          ..setRange(4, 36, other)
          ..[46] = 1
          ..setRange(50, 82, external);
        final socket = _Socket();
        final client = MockClient((request) async {
          final rpc = jsonDecode(request.body) as Map;
          expect(rpc['method'], 'getMultipleAccounts');
          return http.Response(
            jsonEncode({
              'jsonrpc': '2.0',
              'id': rpc['id'],
              'result': {
                'context': {'slot': 100},
                'value': [
                  for (final key in rpc['params'][0] as List)
                    if (key == mintAddress)
                      account(tokenProgram.programId, bytes)
                    else
                      null,
                ],
              },
            }),
            200,
          );
        });
        final reader = JsonRpcMintAccountReader(
          metadataAddressDeriver: const RustMetadataAddressDeriver(),
          client: JsonRpcClient(
            Uri.parse('http://localhost'),
            deserializer: const RustJsonDeserializer(),
            client: client,
          ),
          webSocketClient: socket,
        );
        final stream = StreamIterator(reader.watchMany({mint}));
        addTearDown(stream.cancel);
        expect(await stream.moveNext(), isTrue);
        expect(stream.current[mint]!.supply, TokenAmount(BigInt.zero));
        expect(stream.current[mint]!.extensions, isEmpty);
        expect(stream.current[mint]!.hasTokenMetadataExtension, isFalse);
        expect(stream.current[mint]!.mintAuthority, AccountAddress(other));
        expect(stream.current[mint]!.freezeAuthority, AccountAddress(external));

        bytes[36] = 1;
        socket.notify(mintAddress);
        expect(await stream.moveNext(), isTrue);
        expect(stream.current[mint]!.supply, TokenAmount(BigInt.one));

        bytes.fillRange(36, 44, 255);
        socket.notify(mintAddress);
        expect(await stream.moveNext(), isTrue);
        expect(
          stream.current[mint]!.supply.value,
          (BigInt.one << 64) - BigInt.one,
        );

        // Revoking an authority clears the tag even if its old key is still present.
        bytes[0] = 0;
        socket.notify(mintAddress);
        expect(await stream.moveNext(), isTrue);
        expect(stream.current[mint]!.mintAuthority, isNull);
        expect(stream.current[mint]!.freezeAuthority, AccountAddress(external));

        bytes[46] = 0;
        socket.notify(mintAddress);
        expect(await stream.moveNext(), isTrue);
        expect(stream.current[mint]!.freezeAuthority, isNull);

        // Invalid four-byte option discriminants do not represent an absent authority.
        bytes[47] = 1;
        socket.notify(mintAddress);
        expect(await stream.moveNext(), isTrue);
        expect(stream.current, isEmpty);
      },
    );
  }

  test('emits the first unchanged mint snapshot after a read error', () async {
    var reads = 0;
    final client = MockClient((request) async {
      reads++;
      if (reads == 2) return http.Response('', 503);
      final rpc = jsonDecode(request.body) as Map;
      final bytes = Uint8List(82)
        ..[44] = reads < 5 ? 6 : 9
        ..[45] = 1;
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {
            'context': {'slot': 100},
            'value': [account(TokenProgram.original.programId, bytes), null],
          },
        }),
        200,
      );
    });
    final reader = JsonRpcMintAccountReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: JsonRpcClient(
        Uri.parse('http://localhost'),
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
      webSocketClient: _Socket(),
      config: const JsonRpcMintAccountReaderConfig(
        refreshInterval: Duration(milliseconds: 10),
      ),
    );
    await expectLater(
      reader
          .watchMany({mint})
          .map((snapshot) => snapshot[mint]!.decimals.value),
      emitsInOrder([6, emitsError(isA<MintAccountReadFailed>()), 6, 9]),
    );
  });

  test('splits over 100 addresses and returns a mint owned by the original Token Program without metadata and omits missing mints', () async {
    final requests = <int>[];
    final client = MockClient((request) async {
      final rpc = jsonDecode(request.body) as Map;
      final count = (rpc['params'][0] as List).length;
      requests.add(count);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': rpc['id'],
          'result': {
            'context': {'slot': 100},
            'value': [
              for (final key in rpc['params'][0] as List)
                if (key == mintAddress)
                  account(
                    TokenProgram.original.programId,
                    Uint8List(82)
                      ..[44] = 9
                      ..[45] = 1,
                  )
                else
                  null,
            ],
          },
        }),
        200,
      );
    });
    final reader = JsonRpcMintAccountReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: JsonRpcClient(
        Uri.parse('http://localhost'),
        deserializer: const RustJsonDeserializer(),
        client: client,
      ),
      webSocketClient: _Socket(),
    );
    expect(await reader.watchMany({}).first, isEmpty);
    expect(requests, isEmpty);
    final mints = {
      for (var i = 0; i < 51; i++)
        MintAccountAddress(AccountAddress(Uint8List(32)..first = i)),
    };
    expect(await reader.watchMany(mints).first, {
      mint: MintAccount(
        lamports: Lamports(BigInt.from(456)),
        data: AccountData(
          Uint8List(82)
            ..[44] = 9
            ..[45] = 1,
        ),
        address: mint,
        program: TokenProgram.original,
        decimals: TokenDecimals(9),
        supply: TokenAmount(BigInt.zero),
      ),
    });
    expect(requests, [100, 2]);
  });

  test('metadata simulation requires a current response context', () {
    const method = SimulateMetadataEmit(
      address: 'mint',
      owner: 'program',
      feePayer: 'payer',
      minContextSlot: 111,
    );
    for (final slot in [null, 110]) {
      expect(
        () => method.decodeResult({
          if (slot != null) 'context': {'slot': slot},
          'value': {'err': null},
        }),
        throwsA(isA<JsonRpcInvalidResponse>()),
      );
    }
    expect(
      method.decodeResult({
        'context': {'slot': 111},
        'value': {'err': null},
      }),
      isNull,
    );
  });
}
