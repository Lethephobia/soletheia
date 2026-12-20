import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/pmp.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/account_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const pmp = 'ProgM6JCCvbYkfKqJYHePx4xxSUSqJp7rh8Lyv7nk7S';
  const programId = 'Memo4c2pN8afCj432Lb7RMVKi9PbQnnW7ewFFaV3oAH';
  final program = AccountAddress.fromBase58(programId);
  // Independently derived IDL addresses of the original Memo program.
  const canonical = 'SLHB7p2cNB95WboiJMSoPgobEwULXMSUDW9Ugyh3jSF';
  const fallback = 'HvMksmHzpXM6wgBmRD1dJNDLBpDmXqev5G6zmDCK2xpz';
  const anchor = 'EABZWYXm8gUM8oQco1pfhaeBi9FguYC2pCRxvHcEEvm1';
  final foundation = AccountAddress.fromBase58(
    'fndnu15PLXELbLsTqrfbiweBvsBj2o12RoVfkeCCbX2',
  );
  final authority = AccountAddress(Uint8List(32)..last = 23);
  const legacy =
      '{"instructions":[{"name":"write"}],"accounts":[{"name":"Memo"}],'
      '"types":[{"name":"Info","type":{"kind":"struct"}}],"events":[{"name":"Written"}],'
      '"errors":[{"code":6001,"name":"Invalid","msg":"Invalid input"}]}';
  const codama =
      '{"kind":"rootNode","program":{"publicKey":"$programId",'
      '"instructions":[{"name":"memo"}],"definedTypes":[{"name":"Details","type":{"kind":"structTypeNode"}}],'
      '"errors":[{"name":"badMemo","code":1,"message":"Bad memo"}]}}';
  late AccountRpcFixture rpc;
  late http.Client documents;

  Stream<ProgramIdl?> watch() {
    return PmpProgramIdlReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: rpc.client,
      webSocketClient: rpc,
      httpClient: documents,
    ).watch(program);
  }

  Uint8List record(
    List<int> data, {
    bool canonical = true,
    int compression = 0,
    int source = 0,
  }) {
    final bytes = Uint8List(96 + data.length)
      ..[0] = 2
      ..setAll(1, program.bytes)
      ..setAll(33, canonical ? authority.bytes : foundation.bytes)
      ..[65] = 1
      ..[66] = canonical ? 1 : 0
      ..setAll(67, utf8.encode('idl'))
      ..[83] = 1
      ..[84] = compression
      ..[85] = 1
      ..[86] = source
      ..setAll(96, data);
    ByteData.sublistView(bytes).setUint32(87, data.length, Endian.little);
    return bytes;
  }

  Uint8List anchorRecord(String text) {
    final data = zlib.encode(utf8.encode(text));
    final bytes = Uint8List(44 + data.length + 8)
      ..setAll(0, [24, 70, 98, 191, 58, 144, 123, 158])
      ..setAll(8, authority.bytes)
      ..setAll(44, data);
    ByteData.sublistView(bytes).setUint32(40, data.length, Endian.little);
    return bytes;
  }

  setUp(() {
    rpc = AccountRpcFixture();
    documents = MockClient(
      (_) async => throw StateError('Unexpected HTTP request'),
    );
  });

  Future<ProgramIdl> readDocument(String text) async {
    rpc.setAccount(canonical, pmp, record(utf8.encode(text)));
    final idl = (await watch().first)!;
    expect(idl.json.value, text);
    return idl;
  }

  test('batches candidate accounts across programs and refreshes only the affected program', () async {
    final reader = PmpProgramIdlReader(
      metadataAddressDeriver: const RustMetadataAddressDeriver(),
      client: rpc.client,
      webSocketClient: rpc,
      httpClient: documents,
    );
    final iterator = StreamIterator(reader.watchMany({program, authority}));
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, {program: null, authority: null});
    expect(rpc.requests.single.params.first, hasLength(6));
    expect(rpc.subscriptions, hasLength(6));
    rpc.requests.clear();
    rpc.setAccount(anchor, programId, anchorRecord(legacy));
    rpc.notify(anchor, 7);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current[program]?.source, ProgramIdlSource.legacyAnchor);
    expect(iterator.current[authority], isNull);
    expect(rpc.requests.single.params.first, [canonical, fallback, anchor]);
  });

  for (final (format, document) in [
    (
      'Anchor',
      '{"metadata":{"name":"memo","version":"1.2.3","spec":"0.1.0"},"instructions":[]}',
    ),
    ('legacy Anchor', '{"name":"memo","version":"1.2.3","instructions":[]}'),
    (
      'Codama',
      '{"kind":"rootNode","version":"9.0.0","program":{"kind":"programNode","name":"memo","version":"1.2.3","instructions":[]}}',
    ),
  ]) {
    test('reads the program identity from $format', () async {
      final idl = await readDocument(document);
      expect(idl.name, const ProgramName('memo'));
      expect(idl.version, '1.2.3');
    });
  }

  test(
    'decodes Anchor account groups, PDA seeds and generic wire types',
    () async {
      final idl = await readDocument('''
    {
      "instructions": [{
        "name": "write", "docs": ["Append a message."], "discriminator": [1, 255],
        "accounts": [
          {"name": "system", "address": "$programId"},
          {"name": "group", "accounts": [{
            "name": "memo", "writable": true, "relations": ["authority"],
            "pda": {
              "seeds": [
                {"kind": "const", "value": [42]},
                {"kind": "arg", "path": "id"},
                {"kind": "account", "path": "authority.key", "account": "Authority"}
              ],
              "program": {"kind": "account", "path": "system"}
            }
          }]}
        ],
        "args": [{"name": "messages", "type": {"vec": {"option": {"defined": {
          "name": "Message", "generics": [{"kind": "type", "type": "u8"}, {"kind": "const", "value": "12"}]
        }}}}}],
        "returns": "pubkey"
      }],
      "accounts": [{"name": "Memo", "discriminator": [5]}],
      "events": [{"name": "Written", "discriminator": [6]}],
      "types": [{
        "name": "Message", "repr": {"kind": "c", "align": 8},
        "generics": [{"kind": "type", "name": "T"}, {"kind": "const", "name": "N", "type": "usize"}],
        "type": {"kind": "struct", "fields": [
          {"name": "data", "type": {"array": [{"generic": "T"}, {"generic": "N"}]}}
        ]}
      }]
    }
    ''');
      final instruction = idl.instructions.single as AnchorIdlInstruction;
      expect(instruction.docs, ['Append a message.']);
      expect(
        instruction.discriminator,
        const ProgramIdlDiscriminator([1, 255]),
      );
      expect(
        instruction.accounts.first,
        ProgramIdlInstructionAccount.single(name: 'system', address: program),
      );
      expect(
        instruction.accounts.last,
        const ProgramIdlInstructionAccount.composite(
          name: 'group',
          accounts: [
            ProgramIdlInstructionAccount.single(
              name: 'memo',
              writable: true,
              relations: ['authority'],
              pda: ProgramIdlPda(
                seeds: [
                  ProgramIdlSeed.constant([42]),
                  ProgramIdlSeed.arg('id'),
                  ProgramIdlSeed.account(
                    path: 'authority.key',
                    account: 'Authority',
                  ),
                ],
                program: ProgramIdlSeed.account(path: 'system'),
              ),
            ),
          ],
        ),
      );
      expect(
        instruction.args.single,
        const ProgramIdlField(
          name: 'messages',
          type: ProgramIdlType.vec(
            ProgramIdlType.option(
              item: ProgramIdlType.defined(
                name: 'Message',
                generics: [
                  ProgramIdlGenericArg.type(ProgramIdlType.primitive('u8')),
                  ProgramIdlGenericArg.constant('12'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(instruction.returns, const ProgramIdlType.primitive('pubkey'));
      expect(
        idl.accounts.single,
        const ProgramIdlAccount.anchor(
          name: 'Memo',
          discriminator: ProgramIdlDiscriminator([5]),
        ),
      );
      expect(
        idl.events.single,
        const ProgramIdlEvent.anchor(
          name: 'Written',
          discriminator: ProgramIdlDiscriminator([6]),
        ),
      );
      expect(
        idl.types.single,
        const ProgramIdlTypeDef(
          name: 'Message',
          serialization: 'borsh',
          repr: ProgramIdlRepr(kind: 'c', align: 8),
          generics: [
            ProgramIdlTypeDefGeneric.type('T'),
            ProgramIdlTypeDefGeneric.constant(name: 'N', type: 'usize'),
          ],
          type: ProgramIdlType.struct([
            ProgramIdlField(
              name: 'data',
              type: ProgramIdlType.array(
                item: ProgramIdlType.generic('T'),
                count: ProgramIdlCount.generic('N'),
              ),
            ),
          ]),
        ),
      );
    },
  );

  test(
    'derives only missing legacy Anchor instruction discriminators',
    () async {
      final idl = await readDocument('''
      {"version":"1.0.0","name":"memo","instructions":[
        {"name":"writeMessage"},
        {"name":"custom","discriminator":[4,8]}
      ]}
    ''');
      final first = idl.instructions.first as AnchorIdlInstruction;
      final last = idl.instructions.last as AnchorIdlInstruction;
      expect(
        first.discriminator,
        const ProgramIdlDiscriminator([252, 50, 173, 225, 111, 116, 97, 208]),
      );
      expect(last.discriminator, const ProgramIdlDiscriminator([4, 8]));
      final modern = await readDocument('''
      {"metadata":{"spec":"0.1.0"},"instructions":[{"name":"writeMessage"}]}
    ''');
      expect(
        (modern.instructions.single as AnchorIdlInstruction).discriminator,
        isNull,
      );
    },
  );

  test(
    'keeps legacy Anchor account layouts, flags and indexed event fields',
    () async {
      final idl = await readDocument('''
    {
      "instructions": [{"name": "write", "accounts": [
        {"name": "sender", "isMut": true, "isSigner": true, "isOptional": true}
      ]}],
      "accounts": [{"name": "Memo", "type": {"kind": "struct", "fields": [
        {"name": "body", "type": {"defined": "Message"}}
      ]}}],
      "events": [{"name": "Written", "fields": [
        {"name": "id", "type": "u64", "index": true}
      ]}]
    }
    ''');
      expect(
        idl.instructions.single.accounts.single,
        const ProgramIdlInstructionAccount.single(
          name: 'sender',
          writable: true,
          signer: true,
          optional: true,
        ),
      );
      expect(
        idl.accounts.single,
        const ProgramIdlAccount.anchor(
          name: 'Memo',
          type: ProgramIdlType.struct([
            ProgramIdlField(
              name: 'body',
              type: ProgramIdlType.defined(name: 'Message'),
            ),
          ]),
        ),
      );
      expect(
        idl.events.single,
        const ProgramIdlEvent.anchor(
          name: 'Written',
          fields: [
            ProgramIdlField(
              name: 'id',
              type: ProgramIdlType.primitive('u64'),
              index: true,
            ),
          ],
        ),
      );
    },
  );

  test(
    'keeps Codama PDA definitions and named seed bindings distinct',
    () async {
      final idl = await readDocument('''
    {"kind":"rootNode","program":{
      "kind":"programNode","identifier":"vaults",
      "pdas":[{"kind":"pdaNode","identifier":"vault","programId":"$programId","seeds":[
        {"kind":"constantPdaSeedNode","type":{"kind":"stringTypeNode","encoding":"utf8"},
         "value":{"kind":"stringValueNode","string":"vault"}},
        {"kind":"variablePdaSeedNode","identifier":"owner","type":{"kind":"publicKeyTypeNode"}},
        {"kind":"variablePdaSeedNode","identifier":"id","type":{"kind":"numberTypeNode","format":"u8","endian":"le"}}
      ]}],
      "instructions":[{"identifier":"deposit","accounts":[
        {"identifier":"vault","isWritable":true,"isSigner":false,"defaultValue":{
          "kind":"pdaValueNode","pda":{"kind":"pdaLinkNode","identifier":"vault"},
          "seeds":[
            {"kind":"pdaSeedValueNode","identifier":"id","value":{"kind":"dataValueNode","path":"config.id"}},
            {"kind":"pdaSeedValueNode","identifier":"owner","value":{"kind":"accountValueNode","identifier":"authority"}}
          ],
          "programId":{"kind":"accountValueNode","identifier":"vaultProgram"}
        }},
        {"name":"treasury","isWritable":false,"isSigner":false,"defaultValue":{
          "kind":"pdaValueNode","pda":{"kind":"pdaNode","name":"treasury","seeds":[]}
        }}
      ]}]
    }}
    ''');
      expect(idl.name, const ProgramName('vaults'));
      expect(
        idl.pdas['vault'],
        ProgramIdlPda(
          seeds: const [
            ProgramIdlSeed.value(ProgramIdlValue.string('vault')),
            ProgramIdlSeed.variable('owner'),
            ProgramIdlSeed.variable('id'),
          ],
          program: ProgramIdlSeed.value(ProgramIdlValue.publicKey(program)),
        ),
      );
      final accounts = idl.instructions.single.accounts
          .cast<CodamaIdlInstructionAccount>();
      expect(
        accounts.first.defaultValue,
        const ProgramIdlValue.pda(
          name: 'vault',
          seeds: {
            'id': ProgramIdlValue.argument('config.id'),
            'owner': ProgramIdlValue.account('authority'),
          },
          programId: ProgramIdlValue.account('vaultProgram'),
        ),
      );
      expect(
        accounts.last.defaultValue,
        const ProgramIdlValue.pda(
          name: 'treasury',
          definition: ProgramIdlPda(seeds: []),
        ),
      );
    },
  );

  test(
    'qualifies Codama instructions and resolves only unique legacy names',
    () async {
      final idl = await readDocument('''
    {"kind":"rootNode","program":{"publicKey":"$programId","instructions":[
      {"name":"first","subInstructions":[{"name":"write"}]},
      {"name":"second","subInstructions":[{"name":"group","subInstructions":[
        {"name":"write"},{"name":"read"}
      ]}]}
    ]}}
    ''');
      final entries = idl.allInstructions.toList();
      const category = ProgramIdlCategory.instructions;
      const first = ProgramIdlEntryId('first/write');
      const second = ProgramIdlEntryId('second/group/write');
      expect(entries[1].id, first);
      expect(entries[4].id, second);
      expect(idl.findEntry(category, first), IdlInstructionEntry(entries[1]));
      expect(idl.findEntry(category, second), IdlInstructionEntry(entries[4]));
      expect(
        idl.findEntry(category, const ProgramIdlEntryId('read')),
        IdlInstructionEntry(entries[5]),
      );
      expect(idl.findEntry(category, const ProgramIdlEntryId('write')), isNull);
    },
  );

  test(
    'decodes Codama discriminator rules, arguments and account layouts',
    () async {
      const number = '{"kind":"numberTypeNode","format":"u8","endian":"le"}';
      const u8 = ProgramIdlType.number(format: 'u8', endian: 'le');
      final idl = await readDocument('''
    {"kind": "rootNode", "program": {
      "kind": "programNode", "publicKey": "$programId",
      "instructions": [{
        "kind": "instructionNode", "name": "write",
        "discriminators": [{"kind": "fieldDiscriminatorNode", "name": "tag", "offset": 0}],
        "accounts": [{"name": "authority", "isSigner": "either", "isWritable": false}],
        "arguments": [{"name": "tag", "type": $number, "defaultValueStrategy": "omitted",
          "defaultValue": {"kind": "numberValueNode", "number": 9}}],
        "extraArguments": [{"name": "keys", "type": {"kind": "arrayTypeNode",
          "count": {"kind": "remainderCountNode"}, "item": {"kind": "publicKeyTypeNode"}}}],
        "remainingAccounts": [{"isSigner": true, "value": {"kind": "argumentValueNode", "name": "keys"}}]
      }],
      "accounts": [{"name": "memo", "size": 32,
        "data": {"kind": "structTypeNode", "fields": [{"name": "sender", "type": {"kind": "publicKeyTypeNode"}}]},
        "discriminators": [{"kind": "sizeDiscriminatorNode", "size": 32}]}],
      "events": [{"name": "written", "data": {"kind": "structTypeNode"},
        "discriminators": [{"kind": "constantDiscriminatorNode", "offset": 1,
          "constant": {"kind": "constantValueNode", "type": $number, "value": {"kind": "numberValueNode", "number": 4}}}]}],
      "definedTypes": [{"name": "status", "type": {"kind": "enumTypeNode", "size": $number,
        "variants": [{"name": "ok", "kind": "enumEmptyVariantTypeNode"},
          {"name": "failed", "kind": "enumTupleVariantTypeNode", "discriminator": 5, "tuple": {"kind": "tupleTypeNode", "items": [$number]}}]}}],
      "errors": [{"name": "tooLong", "code": 42, "message": "Too long"}]
    }}
    ''');
      final instruction = idl.instructions.single as CodamaIdlInstruction;
      expect(
        instruction.discriminators.single,
        const ProgramIdlDiscriminatorRule.field(name: 'tag', offset: 0),
      );
      expect(
        instruction.accounts.single,
        const ProgramIdlInstructionAccount.codama(
          name: 'authority',
          isWritable: false,
          isSigner: ProgramIdlSigner.either,
        ),
      );
      expect(
        instruction.arguments.single,
        const ProgramIdlField(
          name: 'tag',
          type: u8,
          defaultValue: ProgramIdlValue.number(9),
          defaultValueStrategy: 'omitted',
        ),
      );
      expect(
        instruction.extraArguments.single.type,
        const ProgramIdlType.array(
          item: ProgramIdlType.primitive('pubkey'),
          count: ProgramIdlCount.remainder(),
        ),
      );
      expect(
        instruction.remainingAccounts.single,
        const ProgramIdlRemainingAccounts(
          value: ProgramIdlValue.argument('keys'),
          isSigner: ProgramIdlSigner.required,
        ),
      );
      expect(
        idl.accounts.single,
        const ProgramIdlAccount.codama(
          name: 'memo',
          size: 32,
          discriminators: [ProgramIdlDiscriminatorRule.size(32)],
          data: ProgramIdlType.struct([
            ProgramIdlField(
              name: 'sender',
              type: ProgramIdlType.primitive('pubkey'),
            ),
          ]),
        ),
      );
      expect(
        idl.events.single,
        const ProgramIdlEvent.codama(
          name: 'written',
          data: ProgramIdlType.struct([]),
          discriminators: [
            ProgramIdlDiscriminatorRule.constant(
              offset: 1,
              constant: ProgramIdlValue.constant(
                type: u8,
                value: ProgramIdlValue.number(4),
              ),
            ),
          ],
        ),
      );
      expect(
        idl.types.single.type,
        const ProgramIdlType.enumeration(
          size: u8,
          variants: [
            ProgramIdlEnumVariant(name: 'ok'),
            ProgramIdlEnumVariant(
              name: 'failed',
              discriminator: 5,
              type: ProgramIdlType.tuple([u8]),
            ),
          ],
        ),
      );
      expect(
        idl.errors.single,
        const ProgramIdlErrorCode(name: 'tooLong', code: 42, msg: 'Too long'),
      );
    },
  );

  test('keeps unsupported type nodes in the source document', () async {
    final idl = await readDocument('''
    {"kind":"rootNode","program":{"kind":"programNode","definedTypes":[
      {"name":"custom","type":{"kind":"customTypeNode","fields":[42]}}
    ]}}
    ''');
    expect(
      idl.types.single.type,
      const ProgramIdlType.unknown('customTypeNode'),
    );
  });

  test('falls back on invalid nested data or excessive nesting', () async {
    rpc.setAccount(anchor, programId, anchorRecord(legacy));
    Object nested = 'u8';
    for (var i = 0; i < 128; i++) {
      nested = {'vec': nested};
    }
    for (final invalid in [
      '{"instructions":[{"name":"write","discriminator":[256]}]}',
      '{"instructions":[{"name":"write","accounts":[{"name":"a","address":"invalid"}]}]}',
      '{"instructions":[],"errors":[{"name":"bad","code":4294967296}]}',
      '{"instructions":[{"name":"write","returns":${jsonEncode(nested)}}]}',
    ]) {
      rpc.setAccount(canonical, pmp, record(utf8.encode(invalid)));
      expect((await watch().first)?.source, ProgramIdlSource.legacyAnchor);
    }
  });

  test('subscribes once, promotes higher priority publications and handles removal', () async {
    final iterator = StreamIterator(watch());
    addTearDown(iterator.cancel);
    Future<ProgramIdl?> next() async {
      expect(await iterator.moveNext(), isTrue);
      return iterator.current;
    }

    expect(await next(), isNull);
    expect(rpc.subscriptions, {canonical, fallback, anchor});
    expect(rpc.requests.single.params.first, [canonical, fallback, anchor]);
    rpc.setAccount(anchor, programId, anchorRecord(legacy));
    rpc.notify(anchor, 42);
    final first = (await next())!;
    expect(first.source, ProgramIdlSource.legacyAnchor);
    expect(first.address.toBase58(), anchor);
    expect(first.authority, authority);
    expect(first.instructions.single.name, 'write');
    expect(first.accounts.single.name, 'Memo');
    expect(first.types.single.name, 'Info');
    expect(first.events.single.name, 'Written');
    expect(
      first.errors.single,
      const ProgramIdlErrorCode(
        name: 'Invalid',
        code: 6001,
        msg: 'Invalid input',
      ),
    );
    expect(first.json.value, legacy);
    expect((rpc.requests.last.params.last as Map)['minContextSlot'], 100);

    rpc.setAccount(
      fallback,
      pmp,
      record(
        gzip.encode(utf8.encode(codama)),
        canonical: false,
        compression: 1,
      ),
    );
    rpc.notify(fallback, 43);
    final second = (await next())!;
    expect(second.source, ProgramIdlSource.foundationPmp);
    expect(second.authority, foundation);
    expect(second.instructions.single.name, 'memo');
    expect(second.types.single.name, 'Details');
    expect(second.errors.single.msg, 'Bad memo');

    rpc.setAccount(
      canonical,
      pmp,
      record(zlib.encode(utf8.encode(codama)), compression: 2),
    );
    rpc.notify(canonical, 44);
    final third = (await next())!;
    expect(third.source, ProgramIdlSource.canonicalPmp);
    expect(third.address.toBase58(), canonical);
    expect(third.authority, authority);
    rpc.accounts.remove(canonical);
    rpc.reconnect();
    expect(await next(), second);
    rpc.accounts.clear();
    rpc.notify(fallback, 45);
    expect(await next(), isNull);
    await iterator.cancel();
    expect(rpc.subscriptions, isEmpty);
  });

  test(
    'a missing URL falls through while transport failures remain retryable',
    () async {
      rpc.setAccount(
        canonical,
        pmp,
        record(utf8.encode('https://example.com/idl.json'), source: 1),
      );
      documents = MockClient((_) async => http.Response('', 404));
      expect(await watch().first, isNull);
      documents = MockClient((_) async => http.Response('', 503));
      await expectLater(watch().first, throwsA(isA<ProgramIdlReadFailed>()));
      rpc.setAccount(anchor, programId, anchorRecord(legacy));
      expect((await watch().first)?.source, ProgramIdlSource.legacyAnchor);
    },
  );

  test(
    'rejects wrong owners, seeds, publishers, target programs and framing',
    () async {
      rpc.setAccount(anchor, programId, anchorRecord(legacy));
      rpc.setAccount(
        fallback,
        pmp,
        record(utf8.encode(codama), canonical: false)..[33] ^= 1,
      );
      for (final invalid in [
        record(utf8.encode(legacy))..[67] = 1,
        record(utf8.encode(legacy))..[1] ^= 1,
        record(utf8.encode(legacy))..[66] = 0,
        record(utf8.encode(legacy))..[90] = 1,
        record(utf8.encode(codama.replaceFirst(programId, pmp))),
        record(utf8.encode('{"address":"$pmp","instructions":[]}')),
        record(utf8.encode('{}')),
        record([1, 2, 3], compression: 2),
        record(zlib.encode(Uint8List(1024 * 1024 + 1)), compression: 2),
      ]) {
        rpc.setAccount(canonical, pmp, invalid);
        expect((await watch().first)?.source, ProgramIdlSource.legacyAnchor);
      }
      rpc.setAccount(canonical, programId, record(utf8.encode(legacy)));
      rpc.setAccount(anchor, pmp, anchorRecord(legacy));
      expect(await watch().first, isNull);
      rpc.setAccount(anchor, programId, anchorRecord(legacy)..[0] = 0);
      expect(await watch().first, isNull);
      rpc.setAccount(anchor, programId, anchorRecord(legacy)..[43] = 1);
      expect(await watch().first, isNull);
    },
  );

  test('tracks external slices and releases the old dependency when switching to a URL', () async {
    final key = authority.toBase58();
    final reference = Uint8List(40)..setAll(0, authority.bytes);
    ByteData.sublistView(reference)
      ..setUint32(32, 4, Endian.little)
      ..setUint32(36, legacy.length, Endian.little);
    rpc.setAccount(canonical, pmp, record(reference, source: 2));
    documents = MockClient((request) async {
      expect(request.url, Uri.https('example.com', 'idl.json'));
      return http.Response(codama, 200);
    });
    final iterator = StreamIterator(watch());
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isNull);
    expect(rpc.subscriptions, contains(key));
    rpc.setAccount(key, programId, utf8.encode('skip${legacy}padding'));
    rpc.notify(key, 10);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current?.json.value, legacy);
    rpc.setAccount(
      canonical,
      pmp,
      record(utf8.encode('https://example.com/idl.json'), source: 1),
    );
    rpc.notify(canonical, 11);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current?.json.value, codama);
    expect(rpc.subscriptions, isNot(contains(key)));
  });

  test('emits the same successful value again after an RPC failure', () async {
    rpc.setAccount(
      canonical,
      pmp,
      record(utf8.encode(legacy))..fillRange(33, 65, 0),
    );
    final recovered = Completer<void>();
    final values = <ProgramIdl?>[];
    final subscription = watch().listen(
      (value) {
        values.add(value);
        if (values.length == 1) {
          rpc.status = 503;
          rpc.reconnect();
        } else {
          recovered.complete();
        }
      },
      onError: (Object error) {
        expect(error, isA<ProgramIdlReadFailed>());
        rpc.status = 200;
        rpc.reconnect();
      },
    );
    addTearDown(subscription.cancel);
    await recovered.future;
    expect(values.first!.authority, isNull);
    expect(values.last, values.first);
  });
}
